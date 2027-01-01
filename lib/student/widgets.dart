import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';

class HoursCard extends StatelessWidget {
  const HoursCard({super.key, this.complete = false, this.actions = const []});
  final bool complete;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    dark: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                complete ? 'Internship status' : 'Verified internship hours',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            StatusPill(complete ? 'School review' : 'Ongoing'),
          ],
        ),
        const SizedBox(height: 17),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: complete ? '400' : '236',
                style: const TextStyle(fontSize: 46, letterSpacing: -2),
              ),
              const TextSpan(
                text: ' / 400 hrs',
                style: TextStyle(fontSize: 19, color: Color(0xffbdcec4)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: complete ? 1 : .59,
          color: paleLeaf,
          backgroundColor: const Color(0xff40574b),
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 11),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                complete ? 'Required hours met' : '59% completed',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                complete ? '100%' : '164 hrs remaining',
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty) ...[const SizedBox(height: 14), ...actions],
      ],
    ),
  );
}

class PlacementTimeline extends StatelessWidget {
  const PlacementTimeline({super.key, this.application = false});
  final bool application;
  @override
  Widget build(BuildContext context) {
    final labels = application
        ? ['Submitted', 'Review', 'Accepted', 'Deployed']
        : ['Accepted', 'Deployed', 'Ongoing', 'Completed'];
    final active = application ? 1 : 2;
    return Padding(
      padding: const EdgeInsets.only(top: 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          4,
          (i) => Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0
                            ? Colors.transparent
                            : const Color(0xffc8d4cb),
                      ),
                    ),
                    Icon(
                      i < active
                          ? Icons.check_circle
                          : i == active
                          ? Icons.radio_button_checked
                          : Icons.circle,
                      color: i > active ? const Color(0xffd6dfd7) : leaf,
                      size: 22,
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 3
                            ? Colors.transparent
                            : const Color(0xffc8d4cb),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  labels[i],
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  i == active
                      ? 'Now'
                      : i > active
                      ? '—'
                      : i == 0
                      ? 'Jan 12'
                      : 'Jan 26',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlacementSummary extends StatelessWidget {
  const PlacementSummary({super.key, this.application = false});
  final bool application;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      children: [
        RecordTile(
          'Northpoint IT Solutions',
          subtitle: 'IT Support Intern',
          icon: Icons.apartment,
          status: application ? 'For review' : 'Ongoing',
        ),
        if (application) ...[
          const Divider(),
          const Text(
            'Applied on 12 Jan 2027 · APP-2027-014',
            style: TextStyle(fontSize: 12, color: muted),
          ),
        ],
        PlacementTimeline(application: application),
      ],
    ),
  );
}

class MetricPair extends StatelessWidget {
  const MetricPair(
    this.first,
    this.firstLabel,
    this.second,
    this.secondLabel, {
    super.key,
  });
  final String first, firstLabel, second, secondLabel;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: _metric(first, firstLabel)),
      const SizedBox(width: 12),
      Expanded(child: _metric(second, secondLabel)),
    ],
  );
  Widget _metric(String value, String label) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    ),
  );
}
