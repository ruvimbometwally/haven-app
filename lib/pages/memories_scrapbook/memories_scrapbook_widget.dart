import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/album_chip/album_chip_widget.dart';
import '/components/bottom_nav4/bottom_nav4_widget.dart';
import '/components/memory_polaroid/memory_polaroid_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'memories_scrapbook_model.dart';
export 'memories_scrapbook_model.dart';

class MemoriesScrapbookWidget extends StatefulWidget {
  const MemoriesScrapbookWidget({super.key});

  static String routeName = 'MemoriesScrapbook';
  static String routePath = '/memoriesScrapbook';

  @override
  State<MemoriesScrapbookWidget> createState() =>
      _MemoriesScrapbookWidgetState();
}

class _MemoriesScrapbookWidgetState extends State<MemoriesScrapbookWidget> {
  late MemoriesScrapbookModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MemoriesScrapbookModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<void> _addMemory(
      DocumentReference? coupleRef, bool isPremium) async {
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
    if (!mounted) return;

    final titleController = TextEditingController();
    final captionController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String selectedCategory =
        (_model.category == null || _model.category == 'All')
            ? 'Home/Life'
            : _model.category!;

    final response = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Add Memory Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(hintText: 'Title')),
                TextField(
                    controller: captionController,
                    decoration:
                        const InputDecoration(hintText: 'Caption (Optional)')),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setModalState(() => selectedDate = date);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Date: ${dateTimeFormat('MMM d, yyyy', selectedDate)}',
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                        const Icon(Icons.calendar_today, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Vacations', 'Anniversaries', 'Dates', 'Home/Life']
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() => selectedCategory = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Add to Scrapbook')),
          ],
        ),
      ),
    );

    if (response != true || titleController.text.trim().isEmpty) return;

    // Use a ValueNotifier to update the loading text dynamically
    final loadingMessage = ValueNotifier<String>('Uploading image...');

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ValueListenableBuilder<String>(
        valueListenable: loadingMessage,
        builder: (context, message, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          'couples/${coupleRef.id}/memories/${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(pickedFile.path));
      await uploadTask;
      
      loadingMessage.value = 'Saving memory details...';
      
      final downloadUrl = await storageRef.getDownloadURL();

      await MemoriesRecord.collection.add(createMemoriesRecordData(
        title: titleController.text.trim(),
        caption: captionController.text.trim(),
        imageUrl: downloadUrl,
        date: selectedDate,
        coupleRef: coupleRef,
        category: selectedCategory,
      ));

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Memory saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving memory: $e')),
        );
      }
    }
  }

  Future<void> _deleteMemory(MemoriesRecord memory) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Memory'),
        content: const Text('Are you sure you want to delete this memory?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await memory.reference.delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Memory deleted')),
        );
      }
    }
  }

  void _viewFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withValues(alpha: 0.9),
            child: Stack(
              children: [
                Center(
                  child: Hero(
                    tag: imageUrl,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: IconButton(
                        icon: const Icon(Icons.close,
                            color: Colors.white, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNav4Widget(),
        ),
        body: AuthUserStreamWidget(
          builder: (context) {
            final coupleRef = currentUserDocument?.coupleRef;

            return StreamBuilder<CouplesRecord>(
              stream: coupleRef != null
                  ? CouplesRecord.getDocument(coupleRef)
                  : const Stream.empty(),
              builder: (context, coupleSnapshot) {
                final isPremium = coupleSnapshot.data?.isPremium ?? false;

                return SafeArea(
                  top: true,
                  child: Column(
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
                            Expanded(
                              child: Column(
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
                                        child: Text(
                                          'Memories',
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                font: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                fontSize: 32.0,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            FlutterFlowIconButton(
                              borderRadius: 9999.0,
                              buttonSize: 40.0,
                              fillColor: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              icon: const Icon(Icons.add_a_photo_rounded,
                                  size: 24.0),
                              onPressed: () => _addMemory(coupleRef, true),
                            ),
                          ],
                        ),
                      ),
                  SizedBox(
                    height: 60.0,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                24.0, 0.0, 24.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.category = 'All';
                                    safeSetState(() {});
                                  },
                                  child: wrapWithModel(
                                    model: _model.albumChipModel1,
                                    updateCallback: () => safeSetState(() {}),
                                    child: AlbumChipWidget(
                                      active: _model.category == 'All',
                                      label: 'All Memories',
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.category = 'Vacations';
                                    safeSetState(() {});
                                  },
                                  child: wrapWithModel(
                                    model: _model.albumChipModel2,
                                    updateCallback: () => safeSetState(() {}),
                                    child: AlbumChipWidget(
                                      active: _model.category == 'Vacations',
                                      label: 'Vacations',
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.category = 'Anniversaries';
                                    safeSetState(() {});
                                  },
                                  child: wrapWithModel(
                                    model: _model.albumChipModel3,
                                    updateCallback: () => safeSetState(() {}),
                                    child: AlbumChipWidget(
                                      active: _model.category == 'Anniversaries',
                                      label: 'Anniversaries',
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.category = 'Dates';
                                    safeSetState(() {});
                                  },
                                  child: wrapWithModel(
                                    model: _model.albumChipModel4,
                                    updateCallback: () => safeSetState(() {}),
                                    child: AlbumChipWidget(
                                      active: _model.category == 'Dates',
                                      label: 'Dates',
                                    ),
                                  ),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    _model.category = 'Home/Life';
                                    safeSetState(() {});
                                  },
                                  child: wrapWithModel(
                                    model: _model.albumChipModel5,
                                    updateCallback: () => safeSetState(() {}),
                                    child: AlbumChipWidget(
                                      active: _model.category == 'Home/Life',
                                      label: 'Home/Life',
                                    ),
                                  ),
                                ),
                              ].divide(const SizedBox(width: 8.0)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<MemoriesRecord>>(
                      stream: coupleRef != null
                          ? queryMemoriesRecord(
                              queryBuilder: (q) {
                                var query =
                                    q.where('couple_ref', isEqualTo: coupleRef);
                                if (_model.category != 'All') {
                                  query = query.where('category',
                                      isEqualTo: _model.category);
                                }
                                return query;
                              },
                            )
                          : Stream.value([]),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final rawMemories = snapshot.data ?? [];
                        final memories = List<MemoriesRecord>.from(rawMemories)
                          ..sort((a, b) {
                            final aTime = a.date ?? DateTime(0);
                            final bTime = b.date ?? DateTime(0);
                            return bTime.compareTo(aTime);
                          });
                        if (memories.isEmpty) {
                          return Center(
                            child: Text(
                              'No memories yet. Add your first one!',
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.all(24.0),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.65,
                          ),
                          itemCount: memories.length,
                          itemBuilder: (context, index) {
                            final memory = memories[index];
                            return MemoryPolaroidWidget(
                              imageDesc: memory.imageUrl,
                              title: memory.title,
                              caption: memory.caption,
                              date: memory.date != null
                                  ? 'When: ${dateTimeFormat('MMM d, yyyy', memory.date!)}'
                                  : 'When: TBD',
                              onDelete: () async => _deleteMemory(memory),
                              onTap: () async => _viewFullImage(memory.imageUrl),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
                },
              );
          },
        ),
      ),
    );
  }
}
