import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/services/auth_service.dart';
import 'package:iTech/services/profile_service.dart';
import 'package:iTech/services/user_session.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();
  final UserSession _userSession = UserSession();
  final AuthService _authService = AuthService();
  
  bool _isLoading = true;
  bool _isLoadingStats = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    // Jika user sudah ada data profile, langsung pakai
    if (_userSession.currentUser?.hasProfileData == true) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Jika belum, load dari API
    final response = await _profileService.getProfile();
    
    if (response.success && response.data != null) {
      _userSession.updateUser(response.data!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to load profile: ${response.message}'),
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshProfile() async {
    setState(() {
      _isLoadingStats = true;
    });

    final response = await _profileService.getStatistics();
    
    if (response.success && response.data != null) {
      _userSession.updateUser(response.data!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          content: const Text('Profile updated'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to update: ${response.message}'),
        ),
      );
    }

    setState(() {
      _isLoadingStats = false;
    });
  }

  void _logout() async {
    // Panggil API logout
    final response = await _authService.logout();
    
    // Clear local session
    _userSession.logout();
    
    // Navigate to login
    Navigator.pushReplacementNamed(context, '/login');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text(response.success ? 'Logout successful' : 'Logged out'),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          'Keluar Akun',
          style: TextStyle(color: AppColors.text),
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun?',
          style: TextStyle(color: AppColors.text.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _logout();
            },
            child: Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _userSession.currentUser;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'No user data',
                style: TextStyle(color: AppColors.text),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: Text('Go to Login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Profile Picture
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.text,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundColor: AppColors.secondary.withOpacity(0.2),
                          child: Icon(
                            Icons.person,
                            color: AppColors.text,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_isLoadingStats)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.refresh, color: AppColors.text),
                onPressed: _isLoadingStats ? null : _refreshProfile,
              ),
            ],
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),
              
              // Statistics Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Kuis Selesai',
                        user.hasProfileData ? '${user.completedQuizzes}' : '0',
                        Icons.quiz,
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Rata-rata Skor',
                        user.hasProfileData ? '${user.averageScore?.toStringAsFixed(1)}%' : '0%',
                        Icons.leaderboard,
                        AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Rank',
                        user.hasProfileData ? (user.rank ?? 'Beginner') : 'Beginner',
                        Icons.emoji_events,
                        Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Profile Information
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Profil',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoItem(
                      Icons.person,
                      'Nama Lengkap',
                      user.name,
                    ),
                    _buildInfoItem(
                      Icons.email,
                      'Email',
                      user.email,
                    ),
                    _buildInfoItem(
                      Icons.phone,
                      'Nomor Telepon',
                      user.phone ?? 'Belum diatur',
                    ),
                    _buildInfoItem(
                      Icons.calendar_today,
                      'Bergabung Pada',
                      user.createdAt.toString().substring(0, 10),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Additional Stats (jika ada)
              if (user.hasProfileData) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Statistik Detail',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoItem(
                        Icons.check_circle,
                        'Jawaban Benar',
                        '${user.totalCorrectAnswers ?? 0}',
                      ),
                      _buildInfoItem(
                        Icons.analytics,
                        'Akurasi',
                        '${user.accuracyRate?.toStringAsFixed(1) ?? '0'}%',
                      ),
                      _buildInfoItem(
                        Icons.question_answer,
                        'Total Soal Dikerjakan',
                        '${user.totalQuestionsAttempted ?? 0}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
              
              // Menu Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengaturan',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildMenuOption(
                      Icons.edit,
                      'Edit Profil',
                      'Ubah data profil Anda',
                      () {
                        Navigator.pushNamed(context, '/edit-profile');
                      },
                    ),
                    _buildMenuOption(
                      Icons.security,
                      'Keamanan',
                      'Ubah password dan keamanan',
                      () {
                        Navigator.pushNamed(context, '/change-password');
                      },
                    ),
                    _buildMenuOption(
                      Icons.quiz,
                      'Riwayat Kuis',
                      'Lihat history kuis yang sudah dikerjakan',
                      () {
                        Navigator.pushNamed(context, '/quiz-history');
                      },
                    ),
                    _buildMenuOption(
                      Icons.help,
                      'Bantuan',
                      'Pusat bantuan dan FAQ',
                      () {
                        // Navigate to help page
                      },
                    ),
                    _buildMenuOption(
                      Icons.info,
                      'Tentang Aplikasi',
                      'Versi dan informasi aplikasi',
                      () {
                        // Navigate to about page
                      },
                    ),
                    _buildMenuOption(
                      Icons.logout,
                      'Keluar',
                      'Keluar dari akun Anda',
                      () {
                        _showLogoutDialog(context);
                      },
                      isLogout: true,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: AppColors.background.withOpacity(0.8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: AppColors.text.withOpacity(0.7),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: AppColors.text.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        subtitle: Text(
          value,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOption(IconData icon, String title, String subtitle, VoidCallback onTap, {bool isLogout = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.background.withOpacity(0.8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout 
                ? Colors.red.withOpacity(0.2)
                : AppColors.primary.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isLogout ? Colors.red : AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.red : AppColors.text,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: AppColors.text.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isLogout ? Colors.red : AppColors.text.withOpacity(0.5),
        ),
        onTap: onTap,
      ),
    );
  }
}