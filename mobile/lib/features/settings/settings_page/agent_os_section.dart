part of '../settings_page.dart';

/// Mobile hand-off to the existing authenticated Agent OS surface.
///
/// Keep this as an external browser hand-off for now: it reuses the user's
/// Tailscale/browser session and avoids embedding a second auth stack in Buzz.
const _agentOsSeoOfficeUri = 'https://agent-os.novacore.lol/seo-office';

class _AgentOsSection extends StatelessWidget {
  const _AgentOsSection();

  Future<void> _open(BuildContext context) async {
    final uri = Uri.parse(_agentOsSeoOfficeUri);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Agent OS kon niet worden geopend. Controleer Tailscale.',
        ),
      ),
    );
  }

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
          onTap: () => _open(context),
        ),
      ],
    );
  }
}
