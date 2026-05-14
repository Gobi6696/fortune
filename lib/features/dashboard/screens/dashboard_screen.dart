import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/auth_service.dart';
import '../../auth/screens/login_screen.dart';
import '../widgets/dashboard_widgets.dart';
import '../../students/screens/student_screen.dart';
import '../../stores/screens/stores_screen.dart';
import '../../public_data/screens/public_data_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const DashboardScreen({super.key, required this.userData});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isDrawerOpen = true;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      drawer: isMobile ? _buildSidebar(context) : null,
      appBar: AppBar(
        title: Text('ERP Mall Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          CircleAvatar(
            backgroundColor: AppColors.accent,
            radius: 16,
            child: Text(
              (widget.userData['fullName'] ?? widget.userData['name'] ?? 'U')[0],
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildStatsGrid(context),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Quick Actions'),
                  const SizedBox(height: 16),
                  _buildModulesGrid(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      color: AppColors.bgCard,
      child: Column(
        children: [
          const SizedBox(height: 24),
          ListTile(
            leading: Icon(Icons.dashboard_rounded, color: AppColors.accent),
            title: Text('Dashboard', style: TextStyle(color: AppColors.textPrimary)),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.inventory_2_rounded, color: AppColors.textSecondary),
            title: Text('Inventory', style: TextStyle(color: AppColors.textSecondary)),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.shopping_cart_rounded, color: AppColors.textSecondary),
            title: Text('Sales', style: TextStyle(color: AppColors.textSecondary)),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.people_rounded, color: AppColors.textSecondary),
            title: Text('Customers', style: TextStyle(color: AppColors.textSecondary)),
            onTap: () {},
          ),
          const Spacer(),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: AppColors.error),
            title: Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, ${widget.userData['fullName'] ?? widget.userData['name'] ?? 'User'} 👋',
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          'Here is what is happening with your business today.',
          style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: Responsive.isMobile(context) ? 1 : 4,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.5,
      children: const [
        StatCard(
          title: 'Total Revenue',
          value: '\$42,500',
          trend: '+12.5%',
          icon: Icons.attach_money_rounded,
          color: Colors.blue,
        ),
        StatCard(
          title: 'Active Orders',
          value: '156',
          trend: '+5.2%',
          icon: Icons.shopping_bag_rounded,
          color: Colors.orange,
        ),
        StatCard(
          title: 'Total Inventory',
          value: '1,240',
          trend: '-2.4%',
          icon: Icons.inventory_2_rounded,
          color: Colors.green,
          isPositive: false,
        ),
        StatCard(
          title: 'Pending Invoices',
          value: '24',
          trend: '+8.1%',
          icon: Icons.receipt_long_rounded,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: Responsive.isMobile(context) ? 2 : 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        DashboardModuleCard(
          title: 'New Quotation',
          icon: Icons.add_chart_rounded,
          color: AppColors.accent,
          onTap: () {},
        ),
        DashboardModuleCard(
          title: 'Inventory Audit',
          icon: Icons.fact_check_rounded,
          color: Colors.blue,
          onTap: () {},
        ),
        DashboardModuleCard(
          title: 'HR Management',
          icon: Icons.badge_rounded,
          color: Colors.orange,
          onTap: () {},
        ),
        DashboardModuleCard(
          title: 'System Logs',
          icon: Icons.terminal_rounded,
          color: Colors.grey,
          onTap: () {},
        ),
        DashboardModuleCard(
          title: 'Student Data',
          icon: Icons.school_rounded,
          color: Colors.indigo,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StudentScreen()),
            );
          },
        ),
        DashboardModuleCard(
          title: 'Stores Management',
          icon: Icons.store_rounded,
          color: Colors.teal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StoresScreen()),
            );
          },
        ),
        DashboardModuleCard(
          title: 'Public Data',
          icon: Icons.people_alt_rounded,
          color: Colors.deepPurple,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PublicDataScreen()),
            );
          },
        ),
      ],
    );
  }
}
