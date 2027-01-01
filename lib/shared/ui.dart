import 'package:flutter/material.dart';

import '../brand.dart';

const softSurface = Color(0xfff2f5f2);
const leaf = Color(0xff3b7057);
const paleLeaf = Color(0xffc5e3ae);

class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.labels,
    required this.icons,
    required this.selected,
    required this.onSelected,
  });
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(14, 0, 14, 14),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Container(
          decoration: BoxDecoration(
            color: softSurface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xffdfe6df)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18182d25),
                blurRadius: 25,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(7),
          child: Row(
            children: List.generate(
              labels.length,
              (i) => Expanded(
                child: Semantics(
                  selected: i == selected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onSelected(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: i == selected ? pine : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icons[i],
                            color: i == selected ? Colors.white : muted,
                            size: 23,
                          ),
                          const SizedBox(height: 5),
                          FittedBox(
                            child: Text(
                              labels[i],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: i == selected ? Colors.white : muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.dark = false});
  final Widget child;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: dark ? pine : softSurface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Material(
      color: Colors.transparent,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: dark ? Colors.white : ink),
        child: child,
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -.4,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            child: Text(
              action!,
              style: const TextStyle(fontSize: 12, color: leaf),
            ),
          ),
      ],
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final warning = [
      'Pending',
      'Review',
      'For review',
      'Draft',
      'To do',
      'School review',
    ].contains(text);
    final revision = text == 'Revision';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: revision
            ? const Color(0xfff5dfdf)
            : warning
            ? const Color(0xfff8ecd1)
            : const Color(0xffd9ebdf),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: revision
              ? const Color(0xffa53a3a)
              : warning
              ? const Color(0xff91601a)
              : leaf,
        ),
      ),
    );
  }
}

class RecordTile extends StatelessWidget {
  const RecordTile(
    this.title, {
    super.key,
    this.subtitle,
    this.icon = Icons.description_outlined,
    this.status,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? status;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(15),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xffe5ece5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: pine, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (status != null)
            StatusPill(status!)
          else if (onTap != null)
            const Icon(Icons.chevron_right, size: 19, color: leaf),
        ],
      ),
    ),
  );
}

class InfoNote extends StatelessWidget {
  const InfoNote(
    this.title,
    this.message, {
    super.key,
    this.icon = Icons.info_outline,
  });
  final String title, message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xffeaf1e6),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: leaf),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: leaf,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: const TextStyle(fontSize: 13, height: 1.5, color: leaf),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class OutlineAction extends StatelessWidget {
  const OutlineAction(this.label, this.onTap, {super.key, this.icon});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: pine,
          minimumSize: const Size(0, 51),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          side: const BorderSide(color: Color(0xffd1ddd3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 9,
          children: [
            if (icon != null) Icon(icon, size: 20),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}

class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: options
          .map(
            (option) => ChoiceChip(
              label: Text(option, style: const TextStyle(fontSize: 12)),
              selected: option == value,
              showCheckmark: false,
              selectedColor: pine,
              backgroundColor: softSurface,
              side: BorderSide.none,
              labelStyle: TextStyle(
                color: option == value ? Colors.white : muted,
              ),
              shape: const StadiumBorder(),
              onSelected: (_) => onChanged(option),
            ),
          )
          .toList(),
    ),
  );
}

class DetailRows extends StatelessWidget {
  const DetailRows(this.values, {super.key});
  final Map<String, String> values;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      children: values.entries
          .map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      entry.value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    ),
  );
}

class LabeledField extends StatelessWidget {
  const LabeledField(
    this.label, {
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.lines = 1,
    this.obscure = false,
    this.suffix,
    this.keyboard,
    this.validator,
    this.onChanged,
  });
  final String label;
  final TextEditingController? controller;
  final String? initialValue, hint;
  final int lines;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          maxLines: lines,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: keyboard,
          validator: validator,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffix,
            filled: true,
            fillColor: const Color(0xfff8faf7),
            contentPadding: const EdgeInsets.all(17),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xffdbe3d8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xffdbe3d8)),
            ),
          ),
        ),
      ],
    ),
  );
}

void previewNotice(BuildContext context, String action) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text('$action — design preview only.')));
