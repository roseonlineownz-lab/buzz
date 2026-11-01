part of '../settings_page.dart';

class _AgentOsSection extends StatelessWidget {
  const _AgentOsSection();

  @override
  Widget build(BuildContext context) {
    return AppListCard(
      label: 'Agent OS & SEO Office',
      children: [
        AppListRow(
          icon: LucideIcons.sparkles,
          title: 'Open SEO Office',
          subtitle: 'Research, Meetings, Search Console en approvals',
          trailing: const _RowChevron(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SeoOfficePage()),
          ),
        ),
      ],
    );
  }
}
