import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'widgets.dart';

class PlacementPages extends StatefulWidget {
  const PlacementPages({super.key, required this.view, required this.open});
  final StudentView view;
  final OpenStudentView open;
  @override
  State<PlacementPages> createState() => _PlacementPagesState();
}

class _PlacementPagesState extends State<PlacementPages> {
  String filter = 'All', query = '';
  bool selectedFile = false;
  static const placements = [
    (
      name: 'Northpoint IT Solutions',
      role: 'IT Support Intern',
      city: 'Tacloban City, Leyte · 3 slots',
      category: 'IT support',
    ),
    (
      name: 'Eastern Digital Studio',
      role: 'Web Development Intern',
      city: 'Alangalang, Leyte · 2 slots',
      category: 'Development',
    ),
    (
      name: 'Metro Network Services',
      role: 'Network Operations Intern',
      city: 'Tacloban City, Leyte',
      category: 'Networking',
    ),
  ];
  static const documents = [
    (name: 'Endorsement letter', detail: 'Uploaded Jan 10', status: 'Approved'),
    (name: 'Resume / CV', detail: 'Uploaded Jan 10', status: 'Approved'),
    (
      name: 'Medical certificate',
      detail: 'Upload a more readable copy',
      status: 'Revision',
    ),
    (name: 'Valid ID', detail: 'Uploaded Jan 11', status: 'Approved'),
    (name: 'Training agreement', detail: 'Uploaded Jan 12', status: 'Pending'),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: switch (widget.view) {
      StudentView.explore => explore(),
      StudentView.placement => placement(context),
      StudentView.application => application(),
      StudentView.requirements => requirements(),
      _ => upload(context),
    },
  );
  List<Widget> explore() {
    final results = placements
        .where(
          (p) =>
              (filter == 'All' || filter == p.category) &&
              '${p.name} ${p.role}'.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return [
      const Text(
        'Find your placement',
        style: TextStyle(
          fontSize: 29,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Organizations posted by your faculty coordinator.',
        style: TextStyle(color: muted, height: 1.5),
      ),
      const SizedBox(height: 18),
      TextField(
        onChanged: (value) => setState(() => query = value),
        decoration: InputDecoration(
          hintText: 'Search by company or role',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: softSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Color(0xffdbe4db)),
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilterChips(
        options: const ['All', 'IT support', 'Development', 'Networking'],
        value: filter,
        onChanged: (value) => setState(() => filter = value),
      ),
      SectionTitle('Available placements', action: '${results.length} results'),
      for (final p in results)
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecordTile(
                p.name,
                subtitle: p.role,
                icon: Icons.apartment,
                status: 'Valid MOA',
              ),
              const SizedBox(height: 8),
              Text(p.city, style: const TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 14),
              OutlineAction('View placement', () {
                if (p == placements.first) {
                  widget.open(StudentView.placement);
                } else {
                  showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (context) => Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            '${p.role}\n${p.city}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          const StatusPill('Valid MOA'),
                          const SizedBox(height: 20),
                          PrimaryAction(
                            'Apply for internship',
                            () => previewNotice(context, 'Application'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }, icon: Icons.chevron_right),
            ],
          ),
        ),
      if (results.isEmpty)
        const InfoNote(
          'No placements found',
          'Try another company name or category.',
        ),
    ];
  }

  List<Widget> placement(BuildContext context) => [
    const SurfaceCard(
      child: Column(
        children: [
          SizedBox(height: 8),
          Icon(Icons.apartment, size: 68, color: leaf),
          SizedBox(height: 14),
          StatusPill('Valid MOA'),
          SizedBox(height: 16),
          Text(
            'Northpoint IT Solutions',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          Text('IT Support Intern', style: TextStyle(color: muted)),
          SizedBox(height: 8),
          Text('⌖ Tacloban City, Leyte', style: TextStyle(color: muted)),
        ],
      ),
    ),
    const MetricPair('400 hrs', 'Required hours', '3', 'Available slots'),
    const SectionTitle('About the internship'),
    const Text(
      'Assist the IT support team with device setup, troubleshooting, documentation and basic network maintenance.',
      style: TextStyle(color: muted, height: 1.6),
    ),
    const SizedBox(height: 14),
    const SectionTitle('Requirements'),
    const SurfaceCard(
      child: Column(
        children: [
          RecordTile(
            'Student endorsement letter',
            icon: Icons.check_circle_outline,
          ),
          Divider(),
          RecordTile('Resume / CV', icon: Icons.check_circle_outline),
          Divider(),
          RecordTile('Medical certificate', icon: Icons.check_circle_outline),
        ],
      ),
    ),
    const InfoNote(
      'Application review',
      'Your faculty coordinator and HTE will be notified. Interviews may be required.',
    ),
    PrimaryAction(
      'Apply for internship',
      () => widget.open(StudentView.application),
    ),
  ];
  List<Widget> application() => [
    const PlacementSummary(application: true),
    const SectionTitle('Application updates'),
    const SurfaceCard(
      child: Column(
        children: [
          RecordTile(
            'Application submitted',
            subtitle: 'Jan 12 · 9:14 AM',
            icon: Icons.check_circle_outline,
            status: 'Done',
          ),
          Divider(),
          RecordTile(
            'Faculty & HTE notified',
            subtitle: 'Awaiting authorized review',
            icon: Icons.schedule,
            status: 'Review',
          ),
          Divider(),
          RecordTile(
            'Interview / examination',
            subtitle: 'If requested by the HTE',
            icon: Icons.calendar_month_outlined,
          ),
        ],
      ),
    ),
    const InfoNote(
      'Next step',
      'Keep your documents complete. You will receive a notification when the application status changes.',
    ),
    OutlineAction(
      'View requirements',
      () => widget.open(StudentView.requirements),
      icon: Icons.description_outlined,
    ),
    OutlineAction(
      'Contact supervisor',
      () => widget.open(StudentView.messages),
      icon: Icons.chat_bubble_outline,
    ),
  ];
  List<Widget> requirements() => [
    const SurfaceCard(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Document completion')),
              StatusPill('3 of 5'),
            ],
          ),
          SizedBox(height: 16),
          Text('60%', style: TextStyle(fontSize: 44)),
          SizedBox(height: 12),
          LinearProgressIndicator(value: .6, color: paleLeaf, minHeight: 8),
          SizedBox(height: 15),
          Text(
            '3 approved · 1 pending · 1 needs revision',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    ),
    FilterChips(
      options: const ['All', 'Pending', 'Revision', 'Approved'],
      value: filter,
      onChanged: (value) => setState(() => filter = value),
    ),
    for (final school in [true, false]) ...[
      SectionTitle(school ? 'School requirements' : 'HTE requirements'),
      SurfaceCard(
        child: Column(
          children: [
            for (final d in school ? documents.take(3) : documents.skip(3))
              if (filter == 'All' || d.status == filter)
                RecordTile(
                  d.name,
                  subtitle: d.detail,
                  status: d.status,
                  onTap: () {
                    if (d.name == 'Medical certificate') {
                      widget.open(StudentView.upload);
                    } else {
                      previewNotice(context, d.name);
                    }
                  },
                ),
          ],
        ),
      ),
    ],
    OutlineAction(
      'Upload requirement',
      () => widget.open(StudentView.upload),
      icon: Icons.upload_outlined,
    ),
  ];
  List<Widget> upload(BuildContext context) => [
    const Text(
      'Medical certificate',
      style: TextStyle(fontSize: 29, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 12),
    const Text(
      'Replace the previous submission with a readable copy.',
      style: TextStyle(color: muted),
    ),
    const InfoNote(
      'Reviewer feedback',
      'The previous image was blurry. Please upload a clearer copy.',
    ),
    const LabeledField('Document type', initialValue: 'Medical certificate'),
    SurfaceCard(
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.upload_outlined, size: 42, color: leaf),
          const SizedBox(height: 15),
          const Text(
            'Choose a document',
            style: TextStyle(
              fontSize: 20,
              color: leaf,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text('PDF, JPG or PNG', style: TextStyle(color: muted)),
          const SizedBox(height: 20),
          OutlineAction(
            'Browse files',
            () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (context) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Document selection preview',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Use an illustrative document to preview the selected-file state.',
                      ),
                      const SizedBox(height: 18),
                      PrimaryAction('Use sample document', () {
                        setState(() => selectedFile = true);
                        Navigator.pop(context);
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
    if (selectedFile)
      const SurfaceCard(
        child: RecordTile(
          'Medical_certificate.pdf',
          subtitle: '1.2 MB · Sample document',
          status: 'Ready',
        ),
      ),
    const InfoNote(
      'Before uploading',
      'Check that the document is complete and all details are readable.',
      icon: Icons.verified_user_outlined,
    ),
    PrimaryAction(
      'Submit for review',
      () => previewNotice(
        context,
        selectedFile ? 'Document submission' : 'Choose a document first',
      ),
    ),
    const SizedBox(height: 10),
    OutlineAction('Cancel', () => widget.open(StudentView.requirements)),
  ];
}
