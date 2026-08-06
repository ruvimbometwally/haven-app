import '/auth/firebase_auth/auth_util.dart';
import '/auth/firebase_auth/notification_manager.dart';
import '/backend/backend.dart';
import '/components/agenda_card/agenda_card_widget.dart';
import '/components/premium_paywall/premium_paywall_widget.dart';
import '/components/bottom_nav7/bottom_nav7_widget.dart';
import '/components/day_cell/day_cell_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'shared_calendar_model.dart';
export 'shared_calendar_model.dart';

class SharedCalendarWidget extends StatefulWidget {
  const SharedCalendarWidget({super.key});

  static String routeName = 'SharedCalendar';
  static String routePath = '/sharedCalendar';

  @override
  State<SharedCalendarWidget> createState() => _SharedCalendarWidgetState();
}

class _SharedCalendarWidgetState extends State<SharedCalendarWidget> {
  late SharedCalendarModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SharedCalendarModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    setState(() {
      _model.currentMonth = DateTime(
        _model.currentMonth!.year,
        _model.currentMonth!.month + delta,
        1,
      );
    });
  }

  Future<void> _addEventDialog(
      DocumentReference? coupleRef, bool isPremium) async {
    if (coupleRef == null) return;

    final titleController = TextEditingController();
    final categoryController = TextEditingController();
    DateTime selectedEventDate = _model.selectedDate ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    bool isAllDay = false;
    String repeatMode = 'None';
    DateTime? repeatUntil;

    final response = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(hintText: 'Event Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                      hintText: 'Category (e.g. Date Night, Appt)'),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('All Day'),
                  value: isAllDay,
                  onChanged: (val) => setState(() => isAllDay = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: repeatMode,
                  decoration: const InputDecoration(
                    labelText: 'Repeat',
                    border: OutlineInputBorder(),
                  ),
                  items: ['None', 'Daily', 'Weekly', 'Monthly', 'Yearly']
                      .map((mode) => DropdownMenuItem(
                            value: mode,
                            child: Text(mode),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != 'None' && !isPremium) {
                      Navigator.pop(context, false);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => PremiumPaywallWidget(
                          coupleRef: coupleRef,
                          isPremium: isPremium,
                        ),
                      );
                      return;
                    }
                    setState(() => repeatMode = val!);
                  },
                ),
                if (repeatMode != 'None')
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Repeat Until'),
                    subtitle: Text(repeatUntil == null
                        ? 'Forever'
                        : dateTimeFormat('MMM d, yyyy', repeatUntil!)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: repeatUntil ??
                            selectedEventDate.add(const Duration(days: 30)),
                        firstDate: selectedEventDate,
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        setState(() => repeatUntil = date);
                      }
                    },
                  ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Date'),
                  subtitle:
                      Text(dateTimeFormat('MMM d, yyyy', selectedEventDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedEventDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() => selectedEventDate = date);
                    }
                  },
                ),
                if (!isAllDay)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Time'),
                    subtitle: Text(selectedTime.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (time != null) {
                        setState(() => selectedTime = time);
                      }
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (response == true && titleController.text.isNotEmpty) {
      final finalStartTime = isAllDay
          ? DateTime(selectedEventDate.year, selectedEventDate.month,
              selectedEventDate.day)
          : DateTime(
              selectedEventDate.year,
              selectedEventDate.month,
              selectedEventDate.day,
              selectedTime.hour,
              selectedTime.minute,
            );

      final docRef = await EventsRecord.collection.add(createEventsRecordData(
        title: titleController.text.trim(),
        category: categoryController.text.trim(),
        startTime: finalStartTime,
        endTime: finalStartTime,
        coupleRef: coupleRef,
        isAllDay: isAllDay,
        repeatMode: repeatMode,
        repeatUntil: repeatUntil,
      ));

      // 1. Notify Partner
      /*
      final partnerId = currentUserDocument?.partnerId ?? '';
      if (partnerId.isNotEmpty) {
        await luvNotifications.notifyNewEvent(
            partnerId, titleController.text.trim());
      }

      // 2. Schedule Local Reminder for current user
      // 1 hour before the event
      final reminderTime = finalStartTime.subtract(const Duration(hours: 1));
      await luvNotifications.scheduleEventReminder(
        id: docRef.id.hashCode,
        title: 'Upcoming Event: ${titleController.text.trim()}',
        body: isAllDay ? 'Happening today!' : 'Starts in 1 hour',
        scheduledDate: reminderTime,
      );
      */
    }
  }

  List<dynamic> _getCombinedEvents(
      List<EventsRecord> firestoreEvents, CouplesRecord? coupleData) {
    List<dynamic> combined = List.from(firestoreEvents);

    if (coupleData == null) return combined;

    // Add Relationship Anniversary
    if (coupleData.relationshipStartDate != null) {
      combined.add({
        'title': 'Our Anniversary ❤️',
        'startTime': coupleData.relationshipStartDate,
        'category': 'Milestone',
        'isAnniversary': true,
      });
    }

    // Add Important Dates
    for (var dateEntry in coupleData.importantDates) {
      DateTime? d;
      String label = 'Special Day';

      if (dateEntry is Map<String, dynamic>) {
        label = dateEntry['label'] ?? 'Special Day';
        if (dateEntry['date'] is DateTime) {
          d = dateEntry['date'];
        } else if (dateEntry['date'] is Timestamp) {
          d = (dateEntry['date'] as Timestamp).toDate();
        }
      }

      if (d != null) {
        combined.add({
          'title': '$label ❤️',
          'startTime': d,
          'category': 'Special',
          'isAnniversary': true,
        });
      }
    }

    return combined;
  }

  List<DateTime?> _generateCalendarDays(DateTime month) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);

    // Weekday returns 1 (Mon) to 7 (Sun)
    // We want our grid to align with M T W T F S S
    int prefixDays = firstDayOfMonth.weekday - 1;

    List<DateTime?> days = [];
    // Add nulls for empty slots at start of month
    for (int i = 0; i < prefixDays; i++) {
      days.add(null);
    }

    // Add days of the month
    for (int i = 1; i <= lastDayOfMonth.day; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    return days;
  }

  bool _shouldShowEventOnDate(dynamic event, DateTime date) {
    DateTime? eventStart;
    DateTime? repeatUntil;
    String repeatMode = 'None';
    bool isAnniversary = false;
    List<DateTime> exceptions = [];

    if (event is EventsRecord) {
      eventStart = event.startTime;
      repeatMode = event.repeatMode;
      repeatUntil = event.repeatUntil;
      exceptions = event.exceptions;
    } else if (event is Map<String, dynamic>) {
      eventStart = event['startTime'] as DateTime?;
      isAnniversary = event['isAnniversary'] == true;
    }

    if (eventStart == null) return false;

    // 1. Check Exceptions (Skipped Occurrences)
    if (exceptions.isNotEmpty) {
      if (exceptions.any((e) =>
          e.year == date.year && e.month == date.month && e.day == date.day)) {
        return false;
      }
    }

    // 2. Exact Date Match
    final bool sameDay = eventStart.year == date.year &&
        eventStart.month == date.month &&
        eventStart.day == date.day;

    if (sameDay) return true;

    // 3. Anniversary Match (Yearly recurrence by month/day)
    if (isAnniversary) {
      return eventStart.month == date.month && eventStart.day == date.day;
    }

    // 4. Recurring Event Logic
    // If repeatMode is None, we already checked sameDay, so it's a miss.
    if (repeatMode == 'None') return false;

    // Only recur if the target date is AFTER the event start date
    if (date.isBefore(DateTime(
        eventStart.year, eventStart.month, eventStart.day))) {
      return false;
    }

    // If repeatUntil is set, check if the date is after it
    if (repeatUntil != null &&
        date.isAfter(DateTime(
            repeatUntil.year, repeatUntil.month, repeatUntil.day, 23, 59))) {
      return false;
    }

    switch (repeatMode) {
      case 'Daily':
        return true;
      case 'Weekly':
        return eventStart.weekday == date.weekday;
      case 'Monthly':
        return eventStart.day == date.day;
      case 'Yearly':
        return eventStart.month == date.month && eventStart.day == date.day;
      default:
        return false;
    }
  }

  Future<void> _deleteEvent(EventsRecord event, DateTime selectedDate) async {
    final bool isRecurring = event.repeatMode != 'None';

    if (!isRecurring) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Event'),
          content: const Text('Are you sure you want to delete this event?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirm == true) {
        final eventId = event.reference.id.hashCode;
        await event.reference.delete();
        // await luvNotifications.cancelReminder(eventId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event deleted')),
          );
        }
      }
      return;
    }

    // Handle Recurring Event deletion
    final String? action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recurring Event'),
        content: const Text(
            'Do you want to delete only this occurrence or the entire series?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'occurrence'),
            child: const Text('This Occurrence'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'series'),
            child: const Text('Entire Series', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (action == 'series') {
      final eventId = event.reference.id.hashCode;
      await event.reference.delete();
      // await luvNotifications.cancelReminder(eventId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Series deleted')),
        );
      }
    } else if (action == 'occurrence') {
      // Add current date to exceptions
      await event.reference.update({
        'exceptions': FieldValue.arrayUnion([
          Timestamp.fromDate(DateTime(
              selectedDate.year, selectedDate.month, selectedDate.day))
        ]),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Occurrence removed')),
        );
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
        drawer: const SideNavWidget(
          selectedPage: 'SharedCalendar',
        ),
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNav7Widget(),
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
                  final coupleData = coupleSnapshot.data;
                  final isPremium = coupleData?.isPremium ?? false;

                  return SingleChildScrollView(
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
                                      Expanded(
                                        child: Text(
                                          'Shared Calendar',
                                          style: FlutterFlowTheme.of(context)
                                              .headlineMedium
                                              .override(
                                                font: GoogleFonts.plusJakartaSans(
                                                  fontWeight: FontWeight.bold,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(context)
                                                          .headlineMedium
                                                          .fontStyle,
                                                ),
                                                color: FlutterFlowTheme.of(context)
                                                    .onPrimaryContainer,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.bold,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .headlineMedium
                                                        .fontStyle,
                                                lineHeight: 1.3,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.chevron_left),
                                        onPressed: () => _changeMonth(-1),
                                      ),
                                      Text(
                                        dateTimeFormat(
                                            'MMMM yyyy', _model.currentMonth!),
                                        style: FlutterFlowTheme.of(context)
                                            .titleMedium
                                            .override(
                                              font: GoogleFonts.plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              color: FlutterFlowTheme.of(context)
                                                  .primaryText,
                                            ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.chevron_right),
                                        onPressed: () => _changeMonth(1),
                                      ),
                                    ],
                                  ),
                                ].divide(const SizedBox(height: 4.0)),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor: Colors.transparent,
                                  icon: Icon(
                                    Icons.add_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .onPrimaryContainer,
                                    size: 28.0,
                                  ),
                                  onPressed: () =>
                                      _addEventDialog(coupleRef, isPremium),
                                ),
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor: Colors.transparent,
                                  icon: Icon(
                                    Icons.settings_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .onPrimaryContainer,
                                    size: 22.0,
                                  ),
                                  onPressed: () async {
                                    context.pushNamed(
                                        SettingsPrivacyWidget.routeName);
                                  },
                                ),
                              ].divide(const SizedBox(width: 8.0)),
                            ),
                          ],
                        ),
                      ),
                      // Calendar Grid
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                for (var day in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                                  SizedBox(
                                    width: 40,
                                    child: Text(
                                      day,
                                      textAlign: TextAlign.center,
                                      style: FlutterFlowTheme.of(context)
                                          .labelSmall
                                          .override(
                                            font: GoogleFonts.outfit(
                                                fontWeight: FontWeight.bold),
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryText,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            StreamBuilder<List<EventsRecord>>(
                                stream: coupleRef != null
                                    ? queryEventsRecord(
                                        queryBuilder: (q) => q.where('couple_ref',
                                            isEqualTo: coupleRef),
                                      )
                                    : Stream.value([]),
                                builder: (context, snapshot) {
                                  final events = snapshot.data ?? [];
                                  /*
                                  if (snapshot.hasData) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      luvNotifications.syncEventReminders(events);
                                    });
                                  }
                                  */
                                  final combinedForDots =
                                      _getCombinedEvents(events, coupleData);
                                  final calendarDays =
                                      _generateCalendarDays(_model.currentMonth!);
                                  final now = DateTime.now();
                                  final today =
                                      DateTime(now.year, now.month, now.day);

                                  return GridView.builder(
                                    padding: EdgeInsets.zero,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      crossAxisSpacing: 8.0,
                                      mainAxisSpacing: 8.0,
                                      childAspectRatio: 0.85,
                                    ),
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: calendarDays.length,
                                    itemBuilder: (context, index) {
                                      final date = calendarDays[index];
                                      if (date == null) {
                                        return const SizedBox();
                                      }
                                      final isSelected =
                                          _model.selectedDate != null &&
                                              _model.selectedDate!.year ==
                                                  date.year &&
                                              _model.selectedDate!.month ==
                                                  date.month &&
                                              _model.selectedDate!.day ==
                                                  date.day;
                                      final isToday = today.year == date.year &&
                                          today.month == date.month &&
                                          today.day == date.day;
                                      final hasEvent = combinedForDots.any(
                                          (e) => _shouldShowEventOnDate(e, date));

                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            _model.selectedDate = date;
                                          });
                                        },
                                        child: DayCellWidget(
                                          isSelected: isSelected,
                                          day: date.day.toString(),
                                          isToday: isToday,
                                          hasEvent: hasEvent,
                                        ),
                                      );
                                    },
                                  );
                                }),
                          ],
                        ),
                      ),
                      const Divider(height: 32),
                      StreamBuilder<List<EventsRecord>>(
                        stream: coupleRef != null
                            ? queryEventsRecord(
                                queryBuilder: (q) =>
                                    q.where('couple_ref', isEqualTo: coupleRef),
                              )
                            : Stream.value([]),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          final allFirestoreEvents = snapshot.data ?? [];
                          final combinedEvents =
                              _getCombinedEvents(allFirestoreEvents, coupleData);

                          final selectedEvents = combinedEvents.where((e) {
                            if (_model.selectedDate == null) return false;
                            return _shouldShowEventOnDate(e, _model.selectedDate!);
                          }).toList()
                            ..sort((a, b) {
                              DateTime? aTime;
                              if (a is EventsRecord) {
                                aTime = a.startTime;
                              } else if (a is Map) {
                                aTime = a['startTime'] as DateTime?;
                              }
                              DateTime? bTime;
                              if (b is EventsRecord) {
                                bTime = b.startTime;
                              } else if (b is Map) {
                                bTime = b['startTime'] as DateTime?;
                              }
                              return (aTime ?? DateTime(0))
                                  .compareTo(bTime ?? DateTime(0));
                            });

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _model.selectedDate != null
                                      ? 'Events for ${dateTimeFormat("MMM d, yyyy", _model.selectedDate!)}'
                                      : 'Select a date',
                                  style:
                                      FlutterFlowTheme.of(context).labelLarge,
                                ),
                                const SizedBox(height: 16),
                                if (selectedEvents.isEmpty)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(32.0),
                                      child: Text('No events for this day.'),
                                    ),
                                  )
                                else
                                  ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: selectedEvents.length,
                                    itemBuilder: (context, index) {
                                      final event = selectedEvents[index];
                                      String title = '';
                                      String timeStr = 'TBD';
                                      String category = '';
                                      
                                      if (event is EventsRecord) {
                                        title = event.title;
                                        if (event.isAllDay) {
                                          timeStr = 'All Day';
                                        } else {
                                          timeStr = event.startTime != null
                                              ? dateTimeFormat(
                                                  'h:mm a', event.startTime!)
                                              : 'TBD';
                                        }
                                        category = event.category;
                                      } else if (event is Map<String, dynamic>) {
                                        title = event['title'] as String;
                                        category = event['category'] as String;
                                        timeStr = 'All Day';
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 12.0),
                                        child: AgendaCardWidget(
                                          tone: FlutterFlowTheme.of(context)
                                              .accent1,
                                          icon: Icon(
                                            Icons.calendar_today,
                                            color: FlutterFlowTheme.of(context)
                                                .primaryText,
                                            size: 24.0,
                                          ),
                                          title: title,
                                          time: timeStr,
                                          category: category,
                                          onDelete: event is EventsRecord
                                              ? () async => await _deleteEvent(
                                                  event, _model.selectedDate!)
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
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
