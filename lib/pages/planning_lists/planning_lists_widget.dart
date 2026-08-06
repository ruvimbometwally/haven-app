import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/bottom_nav5/bottom_nav5_widget.dart';
import '/components/button/button_widget.dart';
import '/components/list_category/list_category_widget.dart';
import '/components/premium_paywall/premium_paywall_widget.dart';
import '/components/note_item/note_item_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'planning_lists_model.dart';
export 'planning_lists_model.dart';

class PlanningListsWidget extends StatefulWidget {
  const PlanningListsWidget({super.key});

  static String routeName = 'PlanningLists';
  static String routePath = '/planningLists';

  @override
  State<PlanningListsWidget> createState() => _PlanningListsWidgetState();
}

class _PlanningListsWidgetState extends State<PlanningListsWidget> {
  late PlanningListsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  Stream<List<ListItemsRecord>>? _allItemsStream;
  DocumentReference? _lastCoupleRef;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PlanningListsModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Stream<List<ListItemsRecord>> _getAllItemsStream(DocumentReference? coupleRef) {
    if (_allItemsStream != null && _lastCoupleRef?.path == coupleRef?.path) {
      return _allItemsStream!;
    }
    _lastCoupleRef = coupleRef;
    if (coupleRef == null) {
      return Stream.value([]);
    }
    _allItemsStream = queryListItemsRecord(
      queryBuilder: (q) => q.where('couple_ref', isEqualTo: coupleRef),
    );
    return _allItemsStream!;
  }

  Future<void> _showListDetails(String listId, DocumentReference? coupleRef) async {
    if (coupleRef == null) return;

    final itemsStream = queryListItemsRecord(
      queryBuilder: (q) => q
          .where('couple_ref', isEqualTo: coupleRef)
          .where('listId', isEqualTo: listId)
          .orderBy('created_at', descending: true),
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.sizeOf(context).height * 0.7,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    listId,
                    style: FlutterFlowTheme.of(context).headlineSmall,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.delete_sweep_rounded,
                          color: FlutterFlowTheme.of(context).error,
                        ),
                        onPressed: () async {
                          final snapshot = await ListItemsRecord.collection
                              .where('couple_ref', isEqualTo: coupleRef)
                              .where('listId', isEqualTo: listId)
                              .get();
                          final items = snapshot.docs;
                          final checkedItems = items.where((d) => (d.data() as Map<String, dynamic>)['isChecked'] == true).toList();

                          if (checkedItems.isNotEmpty) {
                            if (!context.mounted) return;
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Selected'),
                                content: Text('Delete ${checkedItems.length} selected items in "$listId"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: Text(
                                      'Delete Selected',
                                      style: TextStyle(color: FlutterFlowTheme.of(context).error),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              for (var doc in checkedItems) {
                                await doc.reference.delete();
                              }
                            }
                            return;
                          }

                          if (!context.mounted) return;
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Clear List'),
                              content: Text('Delete all items in "$listId"?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text(
                                    'Clear All',
                                    style: TextStyle(color: FlutterFlowTheme.of(context).error),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            for (var doc in items) {
                              await doc.reference.delete();
                            }
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<List<ListItemsRecord>>(
                  stream: itemsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error loading items: ${snapshot.error}',
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return Center(
                        child: Text(
                          'No items yet. Add something below!',
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return CheckboxListTile(
                          value: item.isChecked,
                          title: Text(
                            item.content,
                            style: TextStyle(
                              decoration: item.isChecked ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          onChanged: (val) async {
                            await item.reference.update({'isChecked': val});
                          },
                          secondary: IconButton(
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: FlutterFlowTheme.of(context).error,
                              size: 20.0,
                            ),
                            onPressed: () async {
                              await item.reference.delete();
                            },
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _model.textController,
                        decoration: const InputDecoration(
                          hintText: 'Add new item...',
                        ),
                        onSubmitted: (val) async {
                          if (val.trim().isNotEmpty) {
                            await ListItemsRecord.collection.add(createListItemsRecordData(
                              content: val.trim(),
                              isChecked: false,
                              listId: listId,
                              coupleRef: coupleRef,
                              createdAt: getCurrentTimestamp,
                            ));
                            _model.textController?.clear();
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () async {
                        final val = _model.textController?.text ?? '';
                        if (val.trim().isNotEmpty) {
                          await ListItemsRecord.collection.add(createListItemsRecordData(
                            content: val.trim(),
                            isChecked: false,
                            listId: listId,
                            coupleRef: coupleRef,
                            createdAt: getCurrentTimestamp,
                          ));
                          _model.textController?.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showNewNoteDialog(DocumentReference? coupleRef) async {
    if (coupleRef == null) return;

    final titleController = TextEditingController();
    final contentController = TextEditingController();

    final response = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Shared Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'Note Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(hintText: 'Content...'),
              maxLines: 5,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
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
        drawer: const SideNavWidget(
          selectedPage: 'PlanningLists',
        ),
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNav5Widget(),
        ),
        body: SafeArea(
          top: true,
          child: AuthUserStreamWidget(
            builder: (context) {
              final coupleRef = currentUserDocument?.coupleRef;

              return StreamBuilder<CouplesRecord>(
                stream: coupleRef != null
                    ? CouplesRecord.getDocument(coupleRef)
                    : const Stream.empty(),
                builder: (context, coupleSnapshot) {
                  final isPremium = coupleSnapshot.data?.isPremium ?? false;

                  return StreamBuilder<List<ListItemsRecord>>(
                    stream: _getAllItemsStream(coupleRef),
                    builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading lists: ${snapshot.error}',
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  final allListItems = snapshot.data ?? [];
                  final standardListIds = [
                    'Shopping Wishlist',
                    'Restaurant Wishlist',
                    'Movie List',
                    'Gift Ideas'
                  ];
                  final customPlanNames = allListItems
                      .where((item) => !standardListIds.contains(item.listId))
                      .map((item) => item.listId)
                      .toSet()
                      .toList();

                  return Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            24.0, 24.0, 24.0, 16.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    FlutterFlowIconButton(
                                      borderRadius: 8.0,
                                      buttonSize: 40.0,
                                      fillColor: Colors.transparent,
                                      icon: Icon(
                                        Icons.menu_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .onPrimaryContainer,
                                        size: 24.0,
                                      ),
                                      onPressed: () async {
                                        scaffoldKey.currentState!.openDrawer();
                                      },
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'Planning & Lists',
                                      style: FlutterFlowTheme.of(context)
                                          .headlineMedium
                                          .override(
                                            font: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .onPrimaryContainer,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.bold,
                                            lineHeight: 1.3,
                                          ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Building our life together',
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        font: GoogleFonts.outfit(),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        lineHeight: 1.5,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 4.0)),
                            ),
                            FlutterFlowIconButton(
                              borderRadius: 8.0,
                              buttonSize: 40.0,
                              fillColor: Colors.transparent,
                              icon: Icon(
                                Icons.search_rounded,
                                color: FlutterFlowTheme.of(context)
                                    .onPrimaryContainer,
                                size: 24.0,
                              ),
                              onPressed: () {
                                // Search logic
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          primary: false,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                0.0, 0.0, 0.0, 32.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment:
                                  MainAxisAlignment.start,
                              crossAxisAlignment:
                                  CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      24.0, 0.0, 24.0, 0.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment:
                                        MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Shared Lists',
                                            style: FlutterFlowTheme.of(context)
                                                .titleSmall
                                                .override(
                                                  font: GoogleFonts.plusJakartaSans(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  color: FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                  lineHeight: 1.4,
                                                ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              Icons.delete_forever_rounded,
                                              color: FlutterFlowTheme.of(context)
                                                  .error,
                                              size: 20.0,
                                            ),
                                            onPressed: () async {
                                              final snapshot =
                                                  await ListItemsRecord.collection
                                                      .where('couple_ref',
                                                          isEqualTo: coupleRef)
                                                      .get();
                                              final items = snapshot.docs;
                                              final checkedItems = items.where(
                                                  (d) => (d.data() as Map<String, dynamic>)['isChecked'] == true).toList();

                                              if (checkedItems.isNotEmpty) {
                                                if (!context.mounted) return;
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text('Delete Selected'),
                                                    content: Text('Delete ${checkedItems.length} selected items across all lists?'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.pop(context, false),
                                                        child: const Text('Cancel'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () => Navigator.pop(context, true),
                                                        child: Text(
                                                          'Delete Selected',
                                                          style: TextStyle(color: FlutterFlowTheme.of(context).error),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm == true) {
                                                  for (var doc in checkedItems) {
                                                    await doc.reference.delete();
                                                  }
                                                }
                                                return;
                                              }

                                              if (!context.mounted) return;
                                              final confirm = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text('Clear All Lists'),
                                                  content: const Text(
                                                      'This will delete EVERY item in all your shared lists. This cannot be undone.'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context, false),
                                                      child: const Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context, true),
                                                      child: Text(
                                                        'Delete Everything',
                                                        style: TextStyle(
                                                            color:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .error),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (confirm == true) {
                                                for (var doc in items) {
                                                  await doc.reference.delete();
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          wrapWithModel(
                                            model: _model.listCategoryModel1,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ListCategoryWidget(
                                              tone: FlutterFlowTheme.of(context)
                                                  .secondary,
                                              icon: Icon(
                                                Icons.shopping_cart_rounded,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primaryText,
                                                size: 24.0,
                                              ),
                                              title: 'Shopping Wishlist',
                                              description:
                                                  'Items you wish to shop together.',
                                              count: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                      'Shopping Wishlist')
                                                  .length
                                                  .toString(),
                                              completedCount: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                          'Shopping Wishlist' &&
                                                      e.isChecked)
                                                  .length
                                                  .toString(),
                                              onTap: () => _showListDetails(
                                                  'Shopping Wishlist',
                                                  coupleRef),
                                            ),
                                          ),
                                          wrapWithModel(
                                            model: _model.listCategoryModel2,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ListCategoryWidget(
                                              tone: FlutterFlowTheme.of(context)
                                                  .primary,
                                              icon: Icon(
                                                Icons.restaurant_rounded,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primaryText,
                                                size: 24.0,
                                              ),
                                              title: 'Restaurant Wishlist',
                                              description:
                                                  'Places you want to dine at.',
                                              count: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                      'Restaurant Wishlist')
                                                  .length
                                                  .toString(),
                                              completedCount: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                          'Restaurant Wishlist' &&
                                                      e.isChecked)
                                                  .length
                                                  .toString(),
                                              onTap: () => _showListDetails(
                                                  'Restaurant Wishlist',
                                                  coupleRef),
                                            ),
                                          ),
                                          wrapWithModel(
                                            model: _model.listCategoryModel3,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ListCategoryWidget(
                                              tone: FlutterFlowTheme.of(context)
                                                  .tertiary,
                                              icon: Icon(
                                                Icons.movie_rounded,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primaryText,
                                                size: 24.0,
                                              ),
                                              title: 'Movie List',
                                              description:
                                                  'Movies you want to watch together.',
                                              count: allListItems
                                                  .where((e) =>
                                                      e.listId == 'Movie List')
                                                  .length
                                                  .toString(),
                                              completedCount: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                          'Movie List' &&
                                                      e.isChecked)
                                                  .length
                                                  .toString(),
                                              onTap: () => _showListDetails(
                                                  'Movie List', coupleRef),
                                            ),
                                          ),
                                          wrapWithModel(
                                            model: _model.listCategoryModel4,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ListCategoryWidget(
                                              tone: FlutterFlowTheme.of(context)
                                                  .primary,
                                              icon: Icon(
                                                Icons.card_giftcard_rounded,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primaryText,
                                                size: 24.0,
                                              ),
                                              title: 'Gift Ideas',
                                              description:
                                                  'Future gift inspirations for each other.',
                                              count: allListItems
                                                  .where((e) =>
                                                      e.listId == 'Gift Ideas')
                                                  .length
                                                  .toString(),
                                              completedCount: allListItems
                                                  .where((e) =>
                                                      e.listId ==
                                                          'Gift Ideas' &&
                                                      e.isChecked)
                                                  .length
                                                  .toString(),
                                              onTap: () => _showListDetails(
                                                  'Gift Ideas', coupleRef),
                                            ),
                                          ),
                                        ].divide(const SizedBox(height: 8.0)),
                                      ),
                                    ].divide(const SizedBox(height: 16.0)),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment:
                                      MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsetsDirectional
                                          .fromSTEB(24.0, 0.0, 24.0, 0.0),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Travel & Projects',
                                            style: FlutterFlowTheme.of(
                                                    context)
                                                .titleSmall
                                                .override(
                                                  font: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontWeight:
                                                        FontWeight.w600,
                                                  ),
                                                  color:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .secondaryText,
                                                  letterSpacing: 0.0,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                  lineHeight: 1.4,
                                                ),
                                          ),
                                          InkWell(
                                            onTap: () async {
                                              if (!isPremium) {
                                                await showModalBottomSheet(
                                                  context: context,
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  builder: (context) =>
                                                      PremiumPaywallWidget(
                                                    coupleRef: coupleRef!,
                                                    isPremium: isPremium,
                                                  ),
                                                );
                                                return;
                                              }
                                              final controller =
                                                  TextEditingController();
                                              await showDialog(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text('New Plan'),
                                                  content: TextField(
                                                    controller: controller,
                                                    decoration: const InputDecoration(
                                                        hintText: 'Plan name...'),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(context),
                                                      child: const Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () async {
                                                        if (controller
                                                            .text.isNotEmpty) {
                                                          final name =
                                                              controller.text;
                                                          Navigator.pop(context);
                                                          await _showListDetails(
                                                              name, coupleRef);
                                                        }
                                                      },
                                                      child: const Text('Create'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            child: wrapWithModel(
                                              model: _model.buttonModel,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: ButtonWidget(
                                                icon: Icon(
                                                  Icons.add_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryText,
                                                  size: 24.0,
                                                ),
                                                iconPresent: true,
                                                iconEndPresent: false,
                                                content: 'New Plan',
                                                variant: 'ghost',
                                                size: 'small',
                                                fullWidth: false,
                                                loading: false,
                                                disabled: false,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional
                                                    .fromSTEB(
                                                    24.0, 0.0, 24.0, 0.0),
                                            child: Row(
                                              mainAxisSize:
                                                  MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                if (customPlanNames.isEmpty)
                                                  Text(
                                                    'No plans yet. Click "New Plan" to start!',
                                                    style: FlutterFlowTheme.of(context).bodySmall,
                                                  )
                                                else
                                                  ...customPlanNames.map((planName) => InkWell(
                                                    onTap: () => _showListDetails(
                                                        planName, coupleRef),
                                                    borderRadius:
                                                        BorderRadius.circular(24.0),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(24.0),
                                                      child: Container(
                                                        width: 280.0,
                                                        decoration: BoxDecoration(
                                                          color: FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryBackground,
                                                          borderRadius:
                                                              BorderRadius.circular(24.0),
                                                          shape: BoxShape.rectangle,
                                                          border: Border.all(
                                                            color: FlutterFlowTheme.of(
                                                                    context)
                                                                .alternate,
                                                            width: 1.0,
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment.start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment.stretch,
                                                          children: [
                                                            CachedNetworkImage(
                                                              fadeInDuration:
                                                                  const Duration(
                                                                      milliseconds: 0),
                                                              fadeOutDuration:
                                                                  const Duration(
                                                                      milliseconds: 0),
                                                              imageUrl:
                                                                  'https://dimg.dreamflow.cloud/v1/image/${Uri.encodeComponent(planName)}',
                                                              height: 120.0,
                                                              fit: BoxFit.cover,
                                                              alignment: const Alignment(
                                                                  0.0, 0.0),
                                                            ),
                                                            Padding(
                                                              padding: const EdgeInsets.all(
                                                                  16.0),
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize.min,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment.start,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    planName,
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleMedium
                                                                        .override(
                                                                          font: GoogleFonts
                                                                              .plusJakartaSans(
                                                                            fontWeight:
                                                                                FontWeight
                                                                                    .w600,
                                                                          ),
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight:
                                                                              FontWeight
                                                                                  .w600,
                                                                          lineHeight: 1.4,
                                                                        ),
                                                                  ),
                                                                  Text(
                                                                    '${allListItems.where((e) => e.listId == planName).length} items • ${allListItems.where((e) => e.listId == planName && e.isChecked).length} completed',
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelSmall
                                                                        .override(
                                                                          font: GoogleFonts
                                                                              .outfit(),
                                                                          color:
                                                                              FlutterFlowTheme.of(context)
                                                                                  .secondaryText,
                                                                          letterSpacing:
                                                                              0.0,
                                                                          lineHeight: 1.2,
                                                                        ),
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsetsDirectional
                                                                            .fromSTEB(
                                                                                4.0,
                                                                                0.0,
                                                                                4.0,
                                                                                0.0),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize.max,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Text(
                                                                          'Joint Plan',
                                                                          style: FlutterFlowTheme.of(
                                                                                  context)
                                                                              .labelSmall
                                                                              .override(
                                                                                font: GoogleFonts
                                                                                    .outfit(),
                                                                                color: FlutterFlowTheme.of(
                                                                                        context)
                                                                                    .secondary,
                                                                                letterSpacing:
                                                                                    0.0,
                                                                                lineHeight:
                                                                                    1.2,
                                                                              ),
                                                                        ),
                                                                      ].divide(
                                                                          const SizedBox(
                                                                              width: 4.0)),
                                                                    ),
                                                                  ),
                                                                ].divide(const SizedBox(
                                                                    height: 4.0)),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  )),
                                              ].divide(const SizedBox(
                                                  width: 16.0)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ].divide(const SizedBox(height: 16.0)),
                                ),
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      24.0, 0.0, 24.0, 0.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Shared Notes',
                                            style: FlutterFlowTheme.of(context)
                                                .titleSmall
                                                .override(
                                                  font: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryText,
                                                  letterSpacing: 0.0,
                                                  fontWeight: FontWeight.w600,
                                                  lineHeight: 1.4,
                                                ),
                                          ),
                                          InkWell(
                                            onTap: () =>
                                                _showNewNoteDialog(coupleRef),
                                            child: Text(
                                              'New Note',
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .bodySmall
                                                  .override(
                                                    font: GoogleFonts.outfit(),
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      StreamBuilder<List<JournalEntriesRecord>>(
                                        stream: queryJournalEntriesRecord(
                                          queryBuilder: (q) => q.where(
                                              'couple_ref',
                                              isEqualTo: coupleRef),
                                        ),
                                        builder: (context, snapshot) {
                                          final notes = snapshot.data ?? [];
                                          if (notes.isEmpty) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 24.0),
                                              child: Text(
                                                'No shared notes yet. Tap "New Note" to start!',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmall,
                                              ),
                                            );
                                          }
                                          return GridView.builder(
                                            padding: EdgeInsets.zero,
                                            gridDelegate:
                                                const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 16.0,
                                              mainAxisSpacing: 16.0,
                                              childAspectRatio: 1.0,
                                            ),
                                            primary: false,
                                            shrinkWrap: true,
                                            itemCount: notes.length,
                                            itemBuilder: (context, index) {
                                              final note = notes[index];
                                              return InkWell(
                                                onTap: () {
                                                  context.pushNamed(
                                                      AppreciationJournalWidget
                                                          .routeName);
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(24.0),
                                                child: wrapWithModel(
                                                  model: _model.noteItemModel,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: NoteItemWidget(
                                                    title: note.title,
                                                    author: 'MyLuv',
                                                    date: dateTimeFormat(
                                                        'MMM yyyy',
                                                        note.createdAt!),
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ].divide(const SizedBox(height: 16.0)),
                                  ),
                                ),
                              ].divide(const SizedBox(height: 24.0)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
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
