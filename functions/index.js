const { setGlobalOptions } = require("firebase-functions");
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();

// Global options for cost control
setGlobalOptions({ maxInstances: 10 });

/**
 * Triggers when a new document is created in the 'notifications' collection.
 * Sends a push notification to the recipient using their stored FCM token.
 */
exports.onNotificationTrigger = onDocumentCreated("notifications/{notificationId}", async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
        console.log("No data associated with the event");
        return;
    }

    const data = snapshot.data();
    const recipientUid = data.recipient_uid;

    if (!recipientUid) {
        console.error("No recipient_uid found in notification document");
        return snapshot.ref.update({ status: "error", error: "Missing recipient_uid" });
    }

    try {
        // 1. Get the recipient's FCM token from their user document
        const userDoc = await admin.firestore().collection("users").doc(recipientUid).get();

        if (!userDoc.exists) {
            console.error("User document does not exist:", recipientUid);
            return snapshot.ref.update({ status: "error", error: "User not found" });
        }

        const fcmToken = userDoc.data().fcm_token;

        if (!fcmToken) {
            console.log("No token found for user:", recipientUid);
            return snapshot.ref.update({ status: "no_token" });
        }

        // 2. Construct the message
        const message = {
            notification: {
                title: data.title,
                body: data.body,
            },
            android: {
                notification: {
                    channelId: "high_importance_channel",
                    priority: "high",
                },
            },
            apns: {
                payload: {
                    aps: {
                        sound: "default",
                        badge: 1,
                    },
                },
            },
            data: data.data || {},
            token: fcmToken,
        };

        // 3. Send the message
        await admin.messaging().send(message);
        console.log("Successfully sent message to:", recipientUid);

        return snapshot.ref.update({
            status: "sent",
            sent_at: admin.firestore.FieldValue.serverTimestamp()
        });

    } catch (error) {
        console.error("Error processing notification:", error);
        return snapshot.ref.update({
            status: "error",
            error: error.message
        });
    }
});
