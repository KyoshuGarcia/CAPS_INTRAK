import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'widgets.dart';

// Editable preview content is owned by the student shell and survives page changes.
class ReportDraft {
  String activities =
      'Configured workstations, assisted with printer issues, and updated the IT inventory.';
  String learning =
      'I learned to diagnose connectivity issues and document resolution steps.';
  final skills = <String>[
    'Technical support',
    'Troubleshooting',
    'Documentation',
  ];
}

class ReportPages extends StatefulWidget {
  const ReportPages({
    super.key,
    required this.view,
    required this.open,
    required this.draft,
  });
  final StudentView view;
  final OpenStudentView open;
  final ReportDraft draft;
  @override
  State<ReportPages> createState() => _ReportPagesState();
}

class _ReportPagesState extends State<ReportPages> {
  String filter = 'All';
  bool confirmed = false;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: switch (widget.view) {
      StudentView.reports => reports(),
      StudentView.writeReport => editor(context),
      StudentView.reviewReport => review(context),
      StudentView.performance => performance(),
      _ => careers(),
    },
  );
  List<Widget> reports() => [
    SurfaceCard(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: Text('This week')),
              StatusPill('Due Feb 26'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Week 6', style: TextStyle(fontSize: 43)),
          const SizedBox(height: 10),
          const Text(
            'Feb 22 – Feb 26, 2027',
            style: TextStyle(color: Color(0xffc7d5ca)),
          ),
          const SizedBox(height: 20),
          OutlineAction(
            'Continue draft',
            () => widget.open(StudentView.writeReport),
            icon: Icons.edit_outlined,
          ),
        ],
      ),
    ),
    const MetricPair('5', 'Submitted', '4', 'Reviewed'),
    const SectionTitle('Report history'),
    FilterChips(
      options: const ['All', 'Under review', 'Reviewed'],
      value: filter,
      onChanged: (value) => setState(() => filter = value),
    ),
    SurfaceCard(
      child: Column(
        children: [
          if (filter != 'Under review')
            for (var week = 5; week >= 2; week--)
              RecordTile(
                'Week $week · ${['', '', 'Jan 26–29', 'Feb 1–5', 'Feb 8–12', 'Feb 15–19'][week]}',
                subtitle: 'Weekly accomplishment report',
                status: 'Reviewed',
                onTap: () => widget.open(StudentView.performance),
              ),
          if (filter != 'Reviewed')
            RecordTile(
              'Week 1 · Jan 26',
              subtitle: 'Submitted Jan 27',
              status: 'Review',
              onTap: () => widget.open(StudentView.reviewReport),
            ),
        ],
      ),
    ),
    OutlineAction(
      'Create weekly report',
      () => widget.open(StudentView.writeReport),
      icon: Icons.add,
    ),
    OutlineAction(
      'Performance & feedback',
      () => widget.open(StudentView.performance),
    ),
    OutlineAction('Career suggestions', () => widget.open(StudentView.careers)),
  ];
  List<Widget> editor(BuildContext context) => [
    const Text(
      'Week 6',
      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 12),
    const Text('Feb 22 – Feb 26, 2027', style: TextStyle(color: muted)),
    const SizedBox(height: 20),
    LabeledField(
      'Activities performed',
      initialValue: widget.draft.activities,
      lines: 4,
      onChanged: (value) => widget.draft.activities = value,
    ),
    const SectionTitle('Skills practiced'),
    Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final skill in widget.draft.skills)
          Chip(
            label: Text(skill, style: const TextStyle(fontSize: 12)),
            backgroundColor: const Color(0xffe6efdf),
            side: BorderSide.none,
          ),
        ActionChip(
          label: const Text('+ Add skill'),
          onPressed: () async {
            final skill = await showDialog<String>(
              context: context,
              builder: (_) => const _SkillDialog(),
            );
            if (skill != null &&
                mounted &&
                !widget.draft.skills.contains(skill)) {
              setState(() => widget.draft.skills.add(skill));
            }
          },
        ),
      ],
    ),
    const SizedBox(height: 18),
    LabeledField(
      'Challenges & learnings',
      initialValue: widget.draft.learning,
      lines: 4,
      onChanged: (value) => widget.draft.learning = value,
    ),
    const SectionTitle('Evidence'),
    SurfaceCard(
      child: RecordTile(
        'Attach photo or file',
        subtitle: 'Optional evidence',
        icon: Icons.upload_outlined,
        onTap: () => previewNotice(context, 'Report attachment'),
      ),
    ),
    const InfoNote(
      'AI report assistance',
      'Organize only your provided activities into the approved template.',
      icon: Icons.auto_awesome_outlined,
    ),
    PrimaryAction(
      'Generate report draft',
      () => widget.open(StudentView.reviewReport),
    ),
    const SizedBox(height: 10),
    OutlineAction(
      'Save draft',
      () => previewNotice(context, 'Draft retained for this preview session'),
    ),
  ];
  List<Widget> review(BuildContext context) => [
    const InfoNote(
      'AI-assisted draft preview',
      'Review and edit this content before submission. This preview displays your entries in a report template.',
      icon: Icons.auto_awesome_outlined,
    ),
    SectionTitle(
      'Weekly accomplishment report',
      action: 'Edit ›',
      onTap: () => widget.open(StudentView.writeReport),
    ),
    SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Week 6 · Feb 22–26, 2027',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 23),
          const SectionTitle('Activities accomplished'),
          Text(
            widget.draft.activities,
            style: const TextStyle(color: muted, height: 1.6),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Skills demonstrated'),
          Text(
            widget.draft.skills.join(', '),
            style: const TextStyle(color: muted, height: 1.6),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Learning outcomes'),
          Text(
            widget.draft.learning,
            style: const TextStyle(color: muted, height: 1.6),
          ),
        ],
      ),
    ),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: confirmed,
      onChanged: (value) => setState(() => confirmed = value!),
      title: const Text(
        'I have reviewed the report and confirm it reflects my actual activities.',
        style: TextStyle(fontSize: 13, color: muted),
      ),
    ),
    SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: confirmed
            ? () => previewNotice(context, 'Report submission to HTE')
            : null,
        child: const Text('Submit to HTE'),
      ),
    ),
    const SizedBox(height: 12),
    OutlineAction(
      'Edit draft',
      () => widget.open(StudentView.writeReport),
      icon: Icons.edit_outlined,
    ),
  ];
  List<Widget> performance() => [
    const SurfaceCard(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Latest HTE feedback')),
              StatusPill('Reviewed'),
            ],
          ),
          SizedBox(height: 20),
          Text('Week 5', style: TextStyle(fontSize: 43)),
          SizedBox(height: 18),
          Text('Reviewed by Mr. Reyes · Feb 19'),
        ],
      ),
    ),
    const SectionTitle('Supervisor feedback'),
    const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RecordTile(
            'Mr. Reyes',
            subtitle: 'HTE supervisor',
            status: 'Reviewed',
            icon: Icons.person_outline,
          ),
          SizedBox(height: 12),
          Text(
            '“Shows initiative in troubleshooting tasks and communicates issues clearly. Continue improving technical documentation.”',
            style: TextStyle(height: 1.6, color: leaf),
          ),
        ],
      ),
    ),
    const SectionTitle('Evaluation criteria'),
    const DetailRows({
      'Technical skills': 'Very good',
      'Professionalism': 'Very good',
      'Communication': 'Good',
      'Task completion': 'Very good',
    }),
    const SectionTitle('Final evaluation'),
    const InfoNote(
      'Not yet submitted',
      'Final HTE evaluation will be required before completion.',
      icon: Icons.schedule,
    ),
    OutlineAction(
      'View report history',
      () => widget.open(StudentView.reports),
      icon: Icons.description_outlined,
    ),
  ];
  List<Widget> careers() => [
    const SurfaceCard(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Based on reviewed reports'),
          SizedBox(height: 18),
          Text('Build your future.', style: TextStyle(fontSize: 32)),
          SizedBox(height: 14),
          Text(
            'Explore career fields related to your documented skills.',
            style: TextStyle(height: 1.5),
          ),
        ],
      ),
    ),
    const SectionTitle('Your documented skills'),
    Wrap(
      spacing: 7,
      children: ['Technical support', 'Networking', 'Documentation']
          .map(
            (s) => Chip(
              label: Text(s, style: const TextStyle(fontSize: 12)),
              side: BorderSide.none,
              backgroundColor: const Color(0xffe6efdf),
            ),
          )
          .toList(),
    ),
    const SectionTitle('Suggested career fields'),
    for (final career in [
      (
        title: 'IT Support Specialist',
        detail: 'Matches troubleshooting & support',
        explanation: 'Your reviewed work includes device setup and resolving technical issues.',
      ),
      (
        title: 'Junior Network Technician',
        detail: 'Matches connectivity skills',
        explanation:
            'Your records show basic network diagnosis and maintenance.',
      ),
      (
        title: 'IT Operations Assistant',
        detail: 'Matches documentation skills',
        explanation:
            'Your reports include IT inventory and technical documentation.',
      ),
    ])
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RecordTile(
              career.title,
              subtitle: career.detail,
              icon: Icons.work_outline,
            ),
            const Divider(),
            Text(
              career.explanation,
              style: const TextStyle(color: muted, height: 1.6),
            ),
          ],
        ),
      ),
    const InfoNote(
      'Career guidance',
      'These illustrative suggestions are informational and should be based on reviewed accomplishments. Employment is not guaranteed.',
    ),
  ];
}

class _SkillDialog extends StatefulWidget {
  const _SkillDialog();
  @override
  State<_SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<_SkillDialog> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add skill'),
    content: TextField(
      controller: controller,
      autofocus: true,
      decoration: const InputDecoration(labelText: 'Skill practiced'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          if (controller.text.trim().isNotEmpty) {
            Navigator.pop(context, controller.text.trim());
          }
        },
        child: const Text('Add'),
      ),
    ],
  );
}
