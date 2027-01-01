import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'widgets.dart';

class AttendancePages extends StatefulWidget {
  const AttendancePages({super.key, required this.view, required this.open});
  final StudentView view;
  final OpenStudentView open;
  @override
  State<AttendancePages> createState() => _AttendancePagesState();
}

class _AttendancePagesState extends State<AttendancePages> {
  String filter = 'All';
  DateTime date = DateTime(2027, 2, 18);
  TimeOfDay start = const TimeOfDay(hour: 8, minute: 0),
      end = const TimeOfDay(hour: 17, minute: 0);
  String reason = 'Location verification unavailable';
  static const records = [
    (title: 'Tue, Feb 23', detail: '8:02 AM · On duty', status: 'Ongoing'),
    (
      title: 'Mon, Feb 22',
      detail: '8:01 AM–5:00 PM · 8 hrs',
      status: 'Verified',
    ),
    (
      title: 'Fri, Feb 19',
      detail: '8:05 AM–5:00 PM · 8 hrs',
      status: 'Verified',
    ),
    (title: 'Thu, Feb 18', detail: 'Manual · 8 hrs proposed', status: 'Review'),
    (
      title: 'Wed, Feb 17',
      detail: '8:01 AM–5:00 PM · 8 hrs',
      status: 'Verified',
    ),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: switch (widget.view) {
      StudentView.attendance => attendance(),
      StudentView.history => history(),
      StudentView.verify => verify(context),
      _ => exception(context),
    },
  );
  List<Widget> attendance() => [
    SurfaceCard(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: Text('Tuesday, 23 February')),
              StatusPill('On duty'),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            '08:02 AM',
            style: TextStyle(fontSize: 42, letterSpacing: -1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Time in recorded · Location confirmed',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 14),
          OutlineAction(
            'Time out',
            () => widget.open(StudentView.verify),
            icon: Icons.schedule,
          ),
        ],
      ),
    ),
    const MetricPair('8:02 AM', 'Time in', '—', 'Time out'),
    SectionTitle(
      'This week',
      action: 'History ›',
      onTap: () => widget.open(StudentView.history),
    ),
    const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '8 hrs of 40 hrs',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 18),
          WeekBars(),
        ],
      ),
    ),
    const SectionTitle('Recent attendance'),
    SurfaceCard(
      child: Column(
        children: [
          for (final record in records.skip(1).take(3))
            RecordTile(
              record.title,
              subtitle: record.detail,
              status: record.status,
              icon: Icons.schedule,
              onTap: () => widget.open(StudentView.history),
            ),
        ],
      ),
    ),
    OutlineAction(
      'Report an attendance issue',
      () => widget.open(StudentView.exception),
      icon: Icons.add,
    ),
  ];
  List<Widget> history() {
    final visible = records
        .where(
          (r) =>
              filter == 'All' ||
              r.status == filter ||
              (filter == 'Pending' && r.status == 'Review'),
        )
        .toList();
    return [
      const HoursCard(),
      FilterChips(
        options: const ['All', 'Verified', 'Pending', 'Flagged'],
        value: filter,
        onChanged: (value) => setState(() => filter = value),
      ),
      const SectionTitle('February 2027'),
      SurfaceCard(
        child: Column(
          children: [
            for (final r in visible)
              RecordTile(
                r.title,
                subtitle: r.detail,
                status: r.status,
                icon: Icons.schedule,
              ),
            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(18),
                child: Text('No attendance records in this category.'),
              ),
          ],
        ),
      ),
      OutlineAction(
        'Report an attendance issue',
        () => widget.open(StudentView.exception),
        icon: Icons.add,
      ),
    ];
  }

  List<Widget> verify(BuildContext context) => [
    const Text(
      'Confirm your time out',
      style: TextStyle(fontSize: 29, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 14),
    const Text(
      'Capture a live photo at your assigned workplace.',
      style: TextStyle(color: muted, height: 1.5),
    ),
    const SizedBox(height: 18),
    SurfaceCard(
      dark: true,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 155,
            height: 185,
            decoration: BoxDecoration(
              color: const Color(0xff314b3a),
              border: Border.all(color: const Color(0xff92b69b), width: 2),
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Icon(
              Icons.person_outline,
              color: Color(0xffaacdaf),
              size: 90,
            ),
          ),
          const SizedBox(height: 23),
          const Text('Position face inside the frame'),
          const SizedBox(height: 12),
          const Text(
            'Camera preview',
            style: TextStyle(fontSize: 11, color: Color(0xffb8cbbb)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
    const DetailRows({
      'Timestamp': '23 Feb 2027 · 5:00 PM',
      'Location': 'Within HTE area · sample',
    }),
    const InfoNote(
      'Privacy',
      'Photo, location and time are used only for attendance verification by authorized users.',
      icon: Icons.verified_user_outlined,
    ),
    PrimaryAction(
      'Capture & submit',
      () => previewNotice(context, 'Camera capture and attendance submission'),
    ),
    const SizedBox(height: 12),
    OutlineAction(
      'Request manual attendance',
      () => widget.open(StudentView.exception),
    ),
  ];
  List<Widget> exception(BuildContext context) => [
    const Text(
      'Request a correction',
      style: TextStyle(fontSize: 29, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 12),
    const Text(
      'For legitimate issues with photo, GPS or connection.',
      style: TextStyle(color: muted),
    ),
    const SizedBox(height: 18),
    const SectionTitle('Attendance date'),
    OutlineAction('${date.day} / ${date.month} / ${date.year}', () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
      );
      if (picked != null && mounted) setState(() => date = picked);
    }, icon: Icons.calendar_month_outlined),
    Row(
      children: [
        Expanded(
          child: OutlineAction('In · ${start.format(context)}', () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: start,
            );
            if (picked != null && mounted) setState(() => start = picked);
          }, icon: Icons.schedule),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlineAction('Out · ${end.format(context)}', () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: end,
            );
            if (picked != null && mounted) setState(() => end = picked);
          }, icon: Icons.schedule),
        ),
      ],
    ),
    const SectionTitle('Reason'),
    DropdownButtonFormField<String>(
      initialValue: reason,
      isExpanded: true,
      items:
          const [
                'Location verification unavailable',
                'Photo capture unavailable',
                'Connection interrupted',
                'Incorrect attendance record',
              ]
              .map(
                (r) => DropdownMenuItem(
                  value: r,
                  child: Text(r, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
      onChanged: (r) => setState(() => reason = r!),
      decoration: const InputDecoration(border: OutlineInputBorder()),
    ),
    const SizedBox(height: 18),
    const LabeledField(
      'Explanation',
      initialValue: 'I was at the assigned workplace, but my phone could not obtain an accurate GPS reading.',
      lines: 4,
    ),
    const SectionTitle('Supporting evidence'),
    SurfaceCard(
      child: RecordTile(
        'Attach evidence',
        subtitle: 'Optional',
        icon: Icons.upload_outlined,
        onTap: () => previewNotice(context, 'Evidence attachment'),
      ),
    ),
    const InfoNote(
      'Manual review required',
      'Your HTE supervisor will review this record. Hours are not verified until approved.',
    ),
    PrimaryAction(
      'Send request',
      () => previewNotice(context, 'Correction request'),
    ),
  ];
}

class WeekBars extends StatelessWidget {
  const WeekBars({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: List.generate(
      5,
      (i) => Column(
        children: [
          Container(
            width: 27,
            height: 47,
            decoration: BoxDecoration(
              color: i == 0 ? const Color(0xff497f5b) : const Color(0xffe1e8df),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ['M', 'T', 'W', 'T', 'F'][i],
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    ),
  );
}
