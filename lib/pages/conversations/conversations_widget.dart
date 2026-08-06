import 'dart:io';
import '/auth/firebase_auth/auth_util.dart';
import '/auth/firebase_auth/notification_manager.dart';
import '/backend/backend.dart';
import '/components/bottom_nav2/bottom_nav2_widget.dart';
import '/components/chat_bubble/chat_bubble_widget.dart';
import '/components/voice_note/voice_note_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'conversations_model.dart';
export 'conversations_model.dart';

class ConversationsWidget extends StatefulWidget {
  const ConversationsWidget({super.key});

  static String routeName = 'Conversations';
  static String routePath = '/conversations';

  @override
  State<ConversationsWidget> createState() => _ConversationsWidgetState();
}

class _ConversationsWidgetState extends State<ConversationsWidget> {
  late ConversationsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ConversationsModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(
      DocumentReference? coupleRef, String partnerId) async {
    if (_model.textController?.text.trim().isEmpty ?? true) return;
    if (coupleRef == null) return;

    final content = _model.textController!.text.trim();
    _model.textController!.clear();

    await MessagesRecord.collection.add(createMessagesRecordData(
      content: content,
      senderRef: currentUserReference,
      coupleRef: coupleRef,
      timestamp: getCurrentTimestamp,
      isVoiceNote: false,
    ));

    /*
    if (partnerId.isNotEmpty) {
      await luvNotifications.notifyNewMessage(partnerId, content);
    }
    */
  }

  Future<void> _sendMedia(
      DocumentReference? coupleRef, String partnerId) async {
    if (coupleRef == null) return;

    final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Gallery'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ));

    if (source == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading image...')),
      );
    }

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          'couples/${coupleRef.id}/chats/${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(pickedFile.path));
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await MessagesRecord.collection.add(createMessagesRecordData(
        content: '',
        senderRef: currentUserReference,
        coupleRef: coupleRef,
        timestamp: getCurrentTimestamp,
        isVoiceNote: false,
        mediaUrl: downloadUrl,
      ));

      /*
      if (partnerId.isNotEmpty) {
        await luvNotifications.notifyNewMessage(partnerId, 'Sent an image');
      }
      */
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    }
  }

  String _getDateLabel(DateTime? timestamp) {
    if (timestamp == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(timestamp.year, timestamp.month, timestamp.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else {
      return dateTimeFormat('MM/dd/yyyy', timestamp);
    }
  }

  bool _shouldShowDateHeader(List<MessagesRecord> messages, int index) {
    if (index == messages.length - 1) return true;
    final currentMsgDate = messages[index].timestamp;
    final prevMsgDate = messages[index + 1].timestamp;
    if (currentMsgDate == null || prevMsgDate == null) return false;
    return currentMsgDate.year != prevMsgDate.year ||
        currentMsgDate.month != prevMsgDate.month ||
        currentMsgDate.day != prevMsgDate.day;
  }

  Future<void> _togglePin(MessagesRecord message) async {
    await message.reference.update({
      'is_pinned': !message.isPinned,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(message.isPinned ? 'Message unpinned' : 'Message pinned')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        drawer: const SideNavWidget(
          selectedPage: 'Conversations',
        ),
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNav2Widget(),
        ),
        body: SafeArea(
          top: true,
          child: AuthUserStreamWidget(
            builder: (context) {
              if (currentUserDocument == null) {
                return const Center(child: CircularProgressIndicator());
              }

              final coupleRef = currentUserDocument!.coupleRef;
              final partnerId = currentUserDocument!.partnerId;

              return StreamBuilder<UsersRecord>(
                stream: partnerId.isNotEmpty
                    ? UsersRecord.getDocument(
                        UsersRecord.collection.doc(partnerId))
                    : const Stream.empty(),
                builder: (context, partnerSnapshot) {
                  final partnerData = partnerSnapshot.data;
                  final partnerNickname = currentUserDocument?.partnerNickname ?? '';
                  final partnerName = partnerNickname.isNotEmpty
                      ? partnerNickname
                      : (partnerData?.displayName ?? 'Partner');
                  final partnerMood = partnerData?.mood ?? 'Normal';
                  final partnerPreferredPhoto = currentUserDocument?.partnerPhotoUrl ?? '';
                  final partnerPhoto = partnerPreferredPhoto.isNotEmpty
                      ? partnerPreferredPhoto
                      : (partnerData?.photoUrl != null && partnerData!.photoUrl.isNotEmpty
                          ? partnerData.photoUrl
                          : 'https://firebasestorage.googleapis.com/v0/b/haven-ut6jze.firebasestorage.app/o/conversation_page.jpeg?alt=media&token=caf41bcb-9a95-4994-ba8c-61dac012e3cd');

                  return Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context).primaryBackground,
                          shape: BoxShape.rectangle,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  24.0, 16.0, 24.0, 16.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (_model.isSearchActive)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0),
                                        child: TextFormField(
                                          controller: _model.searchController,
                                          autofocus: true,
                                          decoration: InputDecoration(
                                            hintText: 'Search messages...',
                                            hintStyle: FlutterFlowTheme.of(
                                                    context)
                                                .labelSmall,
                                            border: InputBorder.none,
                                            suffixIcon: IconButton(
                                              icon: const Icon(Icons.close),
                                              onPressed: () {
                                                safeSetState(() {
                                                  _model.isSearchActive = false;
                                                  _model.searchController
                                                      ?.clear();
                                                });
                                              },
                                            ),
                                          ),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium,
                                          onChanged: (_) => safeSetState(() {}),
                                        ),
                                      ),
                                    )
                                  else
                                    Expanded(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          FlutterFlowIconButton(
                                            borderRadius: 8.0,
                                            buttonSize: 40.0,
                                            fillColor: Colors.transparent,
                                            icon: Icon(
                                              Icons.menu_rounded,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryText,
                                              size: 24.0,
                                            ),
                                            onPressed: () async {
                                              scaffoldKey.currentState!
                                                  .openDrawer();
                                            },
                                          ),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(9999.0),
                                            child: Container(
                                              width: 44.0,
                                              height: 44.0,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        9999.0),
                                                shape: BoxShape.rectangle,
                                                border: Border.all(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryBackground,
                                                  width: 2.0,
                                                ),
                                              ),
                                              child: CachedNetworkImage(
                                                fadeInDuration: const Duration(
                                                    milliseconds: 0),
                                                fadeOutDuration: const Duration(
                                                    milliseconds: 0),
                                                imageUrl: partnerPhoto,
                                                fit: BoxFit.cover,
                                                alignment:
                                                    const Alignment(0.0, 0.0),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  partnerName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .titleMedium
                                                      .override(
                                                        font: GoogleFonts
                                                            .plusJakartaSans(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleMedium
                                                                  .fontStyle,
                                                        ),
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .onPrimaryContainer,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                                Row(
                                                  mainAxisSize: MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      width: 8.0,
                                                      height: 8.0,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .secondary,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    9999.0),
                                                        shape:
                                                            BoxShape.rectangle,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        partnerMood,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelSmall
                                                                .override(
                                                                  font: GoogleFonts
                                                                      .outfit(
                                                                    fontWeight:
                                                                        FlutterFlowTheme.of(context)
                                                                            .labelSmall
                                                                            .fontWeight,
                                                                    fontStyle:
                                                                        FlutterFlowTheme.of(context)
                                                                            .labelSmall
                                                                            .fontStyle,
                                                                  ),
                                                                  color:
                                                                      FlutterFlowTheme.of(context)
                                                                          .secondary,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FlutterFlowTheme.of(context)
                                                                          .labelSmall
                                                                          .fontWeight,
                                                                  fontStyle:
                                                                      FlutterFlowTheme.of(context)
                                                                          .labelSmall
                                                                          .fontStyle,
                                                                  lineHeight:
                                                                      1.2,
                                                                ),
                                                      ),
                                                    ),
                                                  ].divide(const SizedBox(
                                                      width: 4.0)),
                                                ),
                                              ].divide(const SizedBox(
                                                  height: 4.0)),
                                            ),
                                          ),
                                        ].divide(const SizedBox(width: 16.0)),
                                      ),
                                    ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      FlutterFlowIconButton(
                                        borderRadius: 8.0,
                                        buttonSize: 40.0,
                                        fillColor: Colors.transparent,
                                        icon: Icon(
                                          _model.isSearchActive
                                              ? Icons.search_off_rounded
                                              : Icons.search_rounded,
                                          color: _model.isSearchActive
                                              ? FlutterFlowTheme.of(context)
                                                  .primary
                                              : FlutterFlowTheme.of(context)
                                                  .onPrimaryContainer60,
                                          size: 24.0,
                                        ),
                                        onPressed: () {
                                          safeSetState(() {
                                            _model.isSearchActive =
                                                !_model.isSearchActive;
                                            if (!_model.isSearchActive) {
                                              _model.searchController?.clear();
                                            }
                                          });
                                        },
                                      ),
                                      FlutterFlowIconButton(
                                        borderRadius: 8.0,
                                        buttonSize: 40.0,
                                        fillColor: Colors.transparent,
                                        icon: Icon(
                                          _model.showPinnedOnly
                                              ? Icons.push_pin_rounded
                                              : Icons.push_pin_outlined,
                                          color: _model.showPinnedOnly
                                              ? FlutterFlowTheme.of(context)
                                                  .primary
                                              : FlutterFlowTheme.of(context)
                                                  .onPrimaryContainer60,
                                          size: 24.0,
                                        ),
                                        onPressed: () {
                                          safeSetState(() {
                                            _model.showPinnedOnly =
                                                !_model.showPinnedOnly;
                                          });
                                        },
                                      ),
                                    ].divide(const SizedBox(width: 8.0)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                            height: 1.0,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              shape: BoxShape.rectangle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_model.isSearchActive && !_model.showPinnedOnly)
                      StreamBuilder<List<MessagesRecord>>(
                        stream: coupleRef != null
                            ? queryMessagesRecord(
                                queryBuilder: (q) => q
                                    .where('couple_ref', isEqualTo: coupleRef)
                                    .where('is_pinned', isEqualTo: true),
                              )
                            : Stream.value([]),
                        builder: (context, pinnedSnapshot) {
                          final pinnedMessages = pinnedSnapshot.data ?? [];
                          if (pinnedMessages.isEmpty) return const SizedBox.shrink();

                          final latestPinned = pinnedMessages.last;

                          return Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context).accent4,
                              border: Border(
                                bottom: BorderSide(
                                  color: FlutterFlowTheme.of(context).alternate,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0, vertical: 8.0),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.push_pin_rounded,
                                    size: 16,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Pinned Message',
                                          style: FlutterFlowTheme.of(context)
                                              .labelSmall
                                              .override(
                                                font: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                              ),
                                        ),
                                        Text(
                                          latestPinned.isVoiceNote
                                              ? 'Voice Note'
                                              : (latestPinned.content.isEmpty
                                                  ? 'Image'
                                                  : latestPinned.content),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 16),
                                    onPressed: () => _togglePin(latestPinned),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    Expanded(
                      child: StreamBuilder<List<MessagesRecord>>(
                        stream: coupleRef != null
                            ? queryMessagesRecord(
                                queryBuilder: (q) => q.where('couple_ref',
                                    isEqualTo: coupleRef),
                              )
                            : Stream.value([]),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !snapshot.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          final rawMessages = snapshot.data ?? [];
                          // Filter and Sort in memory
                          var messages = List<MessagesRecord>.from(rawMessages);

                          if (_model.showPinnedOnly) {
                            messages =
                                messages.where((m) => m.isPinned).toList();
                          }

                          if (_model.isSearchActive &&
                              (_model.searchController?.text.isNotEmpty ??
                                  false)) {
                            final searchTerm =
                                _model.searchController!.text.toLowerCase();
                            messages = messages
                                .where((m) =>
                                    m.content.toLowerCase().contains(searchTerm))
                                .toList();
                          }

                          messages.sort((a, b) {
                            final aTime = a.timestamp ?? DateTime(0);
                            final bTime = b.timestamp ?? DateTime(0);
                            return bTime.compareTo(aTime);
                          });
                          if (messages.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No messages yet',
                                    style: FlutterFlowTheme.of(context)
                                        .labelMedium,
                                  ),
                                  Text(
                                    'Start your conversation!',
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          font: GoogleFonts.outfit(),
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryText,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return ListView.builder(
                            padding: const EdgeInsets.all(24.0),
                            reverse: true,
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final isMe = message.senderRef ==
                                  currentUserReference;

                              Widget messageWidget;
                              if (message.isVoiceNote) {
                                messageWidget = Padding(
                                  padding: const EdgeInsets.only(bottom: 24.0),
                                  child: Align(
                                    alignment: isMe
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: InkWell(
                                      onLongPress: () => _togglePin(message),
                                      child: VoiceNoteWidget(
                                        isMe: isMe,
                                        duration:
                                            '0:00', // Need actual duration
                                        time: dateTimeFormat(
                                            'jm', message.timestamp),
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                messageWidget = Padding(
                                  padding: const EdgeInsets.only(bottom: 24.0),
                                  child: Align(
                                    alignment: isMe
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: InkWell(
                                      onLongPress: () => _togglePin(message),
                                      child: Stack(
                                        alignment: isMe
                                            ? Alignment.topRight
                                            : Alignment.topLeft,
                                        children: [
                                          ChatBubbleWidget(
                                            isMe: isMe,
                                            hasMedia:
                                                message.mediaUrl.isNotEmpty,
                                            mediaDesc: message.mediaUrl,
                                            content: message.content,
                                            time: dateTimeFormat(
                                                'jm', message.timestamp),
                                          ),
                                          if (message.isPinned)
                                            Padding(
                                              padding: const EdgeInsets.all(4.0),
                                              child: Icon(
                                                Icons.push_pin_rounded,
                                                size: 14,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }

                              if (_shouldShowDateHeader(messages, index)) {
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 8.0, bottom: 32.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(9999.0),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0, vertical: 6.0),
                                          child: Text(
                                            _getDateLabel(message.timestamp),
                                            style: FlutterFlowTheme.of(context)
                                                .labelSmall
                                                .override(
                                                  font: GoogleFonts.outfit(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .onPrimaryContainer60,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    messageWidget,
                                  ],
                                );
                              }

                              return messageWidget;
                            },
                          );
                        },
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        shape: BoxShape.rectangle,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 1.0,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              shape: BoxShape.rectangle,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                24.0, 16.0, 24.0, 16.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 44.0,
                                  fillColor: Colors.transparent,
                                  icon: Icon(
                                    Icons.add_circle_outline_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 28.0,
                                  ),
                                  onPressed: () => _sendMedia(coupleRef, partnerId),
                                ),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      borderRadius: BorderRadius.circular(24.0),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 16.0),
                                      child: TextFormField(
                                        controller: _model.textController,
                                        decoration: const InputDecoration(
                                          hintText: 'Write a message...',
                                          border: InputBorder.none,
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium,
                                        onFieldSubmitted: (_) =>
                                            _sendMessage(coupleRef, partnerId),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16.0),
                                InkWell(
                                  onTap: () => _sendMessage(coupleRef, partnerId),
                                  child: Container(
                                    width: 48.0,
                                    height: 48.0,
                                    decoration: BoxDecoration(
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      boxShadow: [
                                        BoxShadow(
                                          blurRadius: 12.0,
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          offset: const Offset(0.0, 4.0),
                                          spreadRadius: 0.0,
                                        )
                                      ],
                                      borderRadius:
                                          BorderRadius.circular(9999.0),
                                    ),
                                    alignment: const AlignmentDirectional(
                                        0.0, 0.0),
                                    child: Icon(
                                      Icons.send_rounded,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      size: 24.0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      ),
    );
  }
}
