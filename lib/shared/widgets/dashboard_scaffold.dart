import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// A navigation item for the dashboard sidebar.
class DashboardNavItem {
  final String id;
  final IconData icon;
  final String label;
  final int? badgeCount;
  const DashboardNavItem({
    required this.id,
    required this.icon,
    required this.label,
    this.badgeCount,
  });
}

/// Standard dashboard layout used by all three account types.
/// 
/// - Desktop (>= 900px): fixed left sidebar + content
/// - Tablet (>= 600px): collapsible sidebar + content
/// - Mobile (< 600px): drawer + top app bar
class DashboardScaffold extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData headerIcon;
  final Color headerColor;
  final List<DashboardNavItem> navItems;
  final String selectedNavId;
  final ValueChanged<String> onNavSelected;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const DashboardScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.headerIcon,
    required this.headerColor,
    required this.navItems,
    required this.selectedNavId,
    required this.onNavSelected,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  State<DashboardScaffold> createState() => _DashboardScaffoldState();
}

class _DashboardScaffoldState extends State<DashboardScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 900) {
          return _buildDesktopLayout();
        } else if (width >= 600) {
          return _buildTabletLayout();
        }
        return _buildMobileLayout();
      },
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: AppColors.pale,
      floatingActionButton: widget.floatingActionButton,
      body: Row(
        children: [
          _buildSidebar(width: 260, collapsed: false),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.pale,
      floatingActionButton: widget.floatingActionButton,
      body: Row(
        children: [
          _buildSidebar(width: _sidebarCollapsed ? 72 : 220, collapsed: _sidebarCollapsed),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
  return Scaffold(
    key: _scaffoldKey,
    backgroundColor: AppColors.pale,
    floatingActionButton: widget.floatingActionButton,
    drawer: Drawer(
      child: SafeArea(
        child: _buildSidebar(width: 280, collapsed: false, inDrawer: true),
      ),
    ),
    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: widget.headerColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.headerIcon, color: widget.headerColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: widget.actions,
    ),
    body: widget.body,
  );
}
  Widget _buildSidebar({
    required double width,
    required bool collapsed,
    bool inDrawer = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Brand header
            Padding(
              padding: EdgeInsets.fromLTRB(collapsed ? 12 : 20, 20, collapsed ? 12 : 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.headerColor, widget.headerColor.withValues(alpha: 0.7)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.headerIcon, color: Colors.white, size: 22),
                  ),
                  if (!collapsed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            widget.subtitle,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Collapse toggle (tablet only)
            if (!inDrawer)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: IconButton(
                  icon: Icon(
                    _sidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
                    color: AppColors.textTertiary,
                  ),
                  onPressed: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                ),
              ),

            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 8),

            // Nav items
            Expanded(
              child: ListView.builder(
                itemCount: widget.navItems.length,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemBuilder: (context, index) {
                  final item = widget.navItems[index];
                  final isSelected = item.id == widget.selectedNavId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          if (inDrawer) Navigator.pop(context);
                          widget.onNavSelected(item.id);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: collapsed ? 0 : 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? widget.headerColor.withValues(alpha: 0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: collapsed
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              Icon(
                                item.icon,
                                size: 20,
                                color: isSelected ? widget.headerColor : AppColors.textTertiary,
                              ),
                              if (!collapsed) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                          isSelected ? FontWeight.w900 : FontWeight.w600,
                                      color: isSelected ? widget.headerColor : AppColors.ink,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (item.badgeCount != null && item.badgeCount! > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      item.badgeCount! > 99 ? '99+' : '${item.badgeCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
  return Column(
    children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          children: [
            Icon(widget.headerIcon, color: widget.headerColor, size: 22),
            const SizedBox(width: 10),
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '— ${widget.subtitle}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
            ),
            const Spacer(),
            if (widget.actions != null) ...widget.actions!,
          ],
        ),
      ),
      const Divider(height: 1, color: AppColors.border),
      Expanded(child: widget.body),
    ],
  );
}
}