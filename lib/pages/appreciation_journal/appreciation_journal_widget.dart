import '/auth/firebase_auth/auth_util.dart';
import '/auth/firebase_auth/notification_manager.dart';
import '/backend/backend.dart';
import '/components/appreciation_card/appreciation_card_widget.dart';
import '/components/bottom_nav/bottom_nav_widget.dart';
import '/components/button/button_widget.dart';
import '/components/journal_entry/journal_entry_widget.dart';
import '/components/side_nav/side_nav_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'appreciation_journal_model.dart';
export 'appreciation_journal_model.dart';

class AppreciationJournalWidget extends StatefulWidget {
  const AppreciationJournalWidget({super.key});

  static String routeName = 'AppreciationJournal';
  static String routePath = '/appreciationJournal';

  @override
  State<AppreciationJournalWidget> createState() =>
      _AppreciationJournalWidgetState();
}

class _AppreciationJournalWidgetState extends State<AppreciationJournalWidget> {
  late AppreciationJournalModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AppreciationJournalModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<void> _sendAppreciation(DocumentReference? coupleRef) async {
    if (coupleRef == null) return;
    
    final controller = TextEditingController();
    final response = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Appreciation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Your message...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send')),
        ],
      ),
    );

    if (response == true && controller.text.isNotEmpty) {
      await AppreciationsRecord.collection.add(createAppreciationsRecordData(
        senderId: currentUserUid,
        message: controller.text.trim(),
        category: 'Gratitude',
        toneColor: '#4B39EF',
        coupleRef: coupleRef,
        createdAt: getCurrentTimestamp,
      ));

      final partnerId = currentUserDocument?.partnerId ?? '';
      if (partnerId.isNotEmpty) {
        await luvNotifications.notifyNewAppreciation(partnerId);
      }
    }
  }

  Future<void> _newJournalEntry(DocumentReference? coupleRef) async {
    if (coupleRef == null) return;

    final titleController = TextEditingController();
    final contentController = TextEditingController();

    final response = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Journal Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Title')),
            const SizedBox(height: 12),
            TextField(controller: contentController, decoration: const InputDecoration(hintText: 'Your reflection...'), maxLines: 5),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );

    if (response == true && titleController.text.isNotEmpty) {
      await JournalEntriesRecord.collection.add(createJournalEntriesRecordData(
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        authorId: currentUserUid,
        coupleRef: coupleRef,
        createdAt: getCurrentTimestamp,
      ));

      final partnerId = currentUserDocument?.partnerId ?? '';
      if (partnerId.isNotEmpty) {
        await luvNotifications.notifyNewJournalEntry(
            partnerId, titleController.text.trim());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: AuthUserStreamWidget(
          builder: (context) {
            final coupleRef = currentUserDocument?.coupleRef;

            return SafeArea(
              top: true,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          24.0, 24.0, 24.0, 16.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor: Colors.transparent,
                                  icon: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    size: 24.0,
                                  ),
                                  onPressed: () async {
                                    context.safePop();
                                  },
                                ),
                                const SizedBox(width: 8.0),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appreciation Journal',
                                        style: FlutterFlowTheme.of(context)
                                            .headlineSmall
                                            .override(
                                              font: GoogleFonts
                                                  .plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryText,
                                              letterSpacing: 0.0,
                                            ),
                                      ),
                                      Text(
                                        'Small notes of love.',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Send Appreciation', style: FlutterFlowTheme.of(context).titleMedium),
                              ElevatedButton(
                                onPressed: () => _sendAppreciation(coupleRef),
                                child: const Text('Send New'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          StreamBuilder<List<AppreciationsRecord>>(
                            stream: coupleRef != null
                                ? queryAppreciationsRecord(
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
                              final rawItems = snapshot.data ?? [];
                              final items = List<AppreciationsRecord>.from(
                                  rawItems)
                                ..sort((a, b) {
                                  final aTime = a.createdAt ?? DateTime(0);
                                  final bTime = b.createdAt ?? DateTime(0);
                                  return bTime.compareTo(aTime);
                                });
                              if (items.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No appreciations yet.',
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium,
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return AppreciationCardWidget(
                                    tone: colorFromCssString(item.toneColor),
                                    category: item.category,
                                    message: item.message,
                                    sender: item.senderId == currentUserUid ? 'You' : 'Partner',
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Our Journal', style: FlutterFlowTheme.of(context).titleMedium),
                              ElevatedButton(
                                onPressed: () => _newJournalEntry(coupleRef),
                                child: const Text('New Entry'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          StreamBuilder<List<JournalEntriesRecord>>(
                            stream: coupleRef != null
                                ? queryJournalEntriesRecord(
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
                              final rawItems = snapshot.data ?? [];
                              final items = List<JournalEntriesRecord>.from(
                                  rawItems)
                                ..sort((a, b) {
                                  final aTime = a.createdAt ?? DateTime(0);
                                  final bTime = b.createdAt ?? DateTime(0);
                                  return bTime.compareTo(aTime);
                                });
                              if (items.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No journal entries yet.',
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium,
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return JournalEntryWidget(
                                    date: item.createdAt != null ? dateTimeFormat('MMM d, yyyy', item.createdAt!) : 'Just now',
                                    title: item.title,
                                    excerpt: item.content,
                                    moodIcon: const Icon(Icons.favorite, size: 18),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80.0),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
