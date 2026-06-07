import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'database.dart';
import 'attendance_repository.dart';
import 'attendance_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  final database = AppDatabase();
  final repository = AttendanceRepository(database);

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        Provider<AttendanceRepository>.value(value: repository),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: const VolunteerCampApp(),
    ),
  );
}

class VolunteerCampApp extends StatelessWidget {
  const VolunteerCampApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Volunteer Camp Portal',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF009688), // Deep Teal
          brightness: Brightness.light,
          primary: const Color(0xFF00796B),
          secondary: const Color(0xFF00B0FF),
          tertiary: const Color(0xFF4CAF50),
          background: const Color(0xFFF4F6F6),
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 6),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF009688), // Deep Teal
          brightness: Brightness.dark,
          primary: const Color(0xFF4DB6AC),
          secondary: const Color(0xFF80D8FF),
          tertiary: const Color(0xFF81C784),
        ),
        cardTheme: const CardThemeData(
          elevation: 4,
          margin: EdgeInsets.symmetric(vertical: 6),
        ),
      ),
      home: const MainAttendanceScreen(),
    );
  }
}

class MainAttendanceScreen extends StatefulWidget {
  const MainAttendanceScreen({super.key});

  @override
  State<MainAttendanceScreen> createState() => _MainAttendanceScreenState();
}

class _MainAttendanceScreenState extends State<MainAttendanceScreen> {
  int _currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final repository = Provider.of<AttendanceRepository>(context, listen: false);

    final List<Widget> tabs = [
      const DailyPortalTab(),
      const VolunteerRegistryTab(),
    ];

    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const Icon(Icons.medical_services, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _currentTabIndex == 0
                        ? (provider.isAdminMode ? 'Daily Portal (Admin)' : 'Daily Portal')
                        : (provider.isAdminMode ? 'Registry (Admin)' : 'Volunteer Registry'),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            elevation: 4,
            shadowColor: Theme.of(context).shadowColor,
            backgroundColor: Theme.of(context).colorScheme.primary,
            centerTitle: false,
            actions: [
              if (provider.isAdminMode)
                IconButton(
                  icon: const Icon(Icons.lock_open, color: Colors.greenAccent),
                  tooltip: 'Lock Admin Privileges',
                  onPressed: () {
                    provider.lockAdmin();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Admin Mode Locked.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                )
              else
                IconButton(
                  icon: const Icon(Icons.lock_outline, color: Colors.white),
                  tooltip: 'Unlock Admin Mode',
                  onPressed: () => _showAdminUnlockDialog(context, provider),
                ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () {
                  setState(() {});
                },
              )
            ],
          ),
          body: IndexedStack(
            index: _currentTabIndex,
            children: tabs,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentTabIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentTabIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today),
                label: 'Daily Portal',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Registry',
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAdminUnlockDialog(BuildContext context, AttendanceProvider provider) {
    final TextEditingController pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.admin_panel_settings, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Admin Passcode'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the 4-digit passcode to unlock timing bypasses and master registry controls.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pinController,
                obscureText: true,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Admin PIN',
                  hintText: 'Enter 4-digit PIN',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.password),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                pinController.clear();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final success = provider.unlockAdmin(pinController.text);
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.lock_open, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Admin Privileges Unlocked!'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Invalid Passcode!'),
                        ],
                      ),
                      backgroundColor: Theme.of(context).colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Unlock'),
            ),
          ],
        );
      },
    );
  }
}

/// ==========================================
/// TAB 1: DAILY PORTAL SCREEN
/// ==========================================
class DailyPortalTab extends StatefulWidget {
  const DailyPortalTab({super.key});

  @override
  State<DailyPortalTab> createState() => _DailyPortalTabState();
}

class _DailyPortalTabState extends State<DailyPortalTab> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = Provider.of<AttendanceRepository>(context, listen: false);
    final provider = Provider.of<AttendanceProvider>(context);
    
    return StreamBuilder<List<Volunteer>>(
      stream: repository.watchVolunteersForDate(provider.selectedDateString),
      builder: (context, snapshot) {
        final volunteers = snapshot.data ?? [];
        
        // Calculate analytics
        final totalVolunteers = volunteers.length;
        final normalTeaCount = volunteers.where((v) => v.wantsNormalTea).length;
        final greenTeaCount = volunteers.where((v) => v.wantsGreenTea).length;
        final lunchCount = volunteers.where((v) => v.wantsLunch).length;

        return CustomScrollView(
          slivers: [
            // Top Dashboard Analytics Section
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 0,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selected Date",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  provider.selectedDateString,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                final DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.tryParse(provider.selectedDateString) ?? DateTime.now(),
                                  firstDate: DateTime(2025),
                                  lastDate: DateTime(2035),
                                );
                                if (picked != null) {
                                  final formatted = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                  provider.setSelectedDateString(formatted);
                                }
                              },
                              icon: const Icon(Icons.calendar_month),
                              label: const Text("Select Date"),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Analytics Overview",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      children: [
                        _buildAnalyticsCard(
                          context,
                          title: 'Checked In',
                          count: totalVolunteers,
                          icon: Icons.people_alt,
                          color: Theme.of(context).colorScheme.primaryContainer,
                          textColor: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        _buildAnalyticsCard(
                          context,
                          title: 'Normal Tea',
                          count: normalTeaCount,
                          icon: Icons.local_cafe,
                          color: Colors.amber.shade100,
                          textColor: Colors.amber.shade900,
                        ),
                        _buildAnalyticsCard(
                          context,
                          title: 'Green Tea',
                          count: greenTeaCount,
                          icon: Icons.eco,
                          color: Colors.green.shade100,
                          textColor: Colors.green.shade900,
                        ),
                        _buildAnalyticsCard(
                          context,
                          title: 'Lunches',
                          count: lunchCount,
                          icon: Icons.restaurant,
                          color: Colors.blue.shade100,
                          textColor: Colors.blue.shade900,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Registration & Validation Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRegistrationForm(context, repository),
                    const SizedBox(height: 24),
                    Text(
                      "Attendees on ${provider.selectedDateString} (${volunteers.length})",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // List of checked-in volunteers
            volunteers.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              'No volunteers checked in for ${provider.selectedDateString} yet.',
                              style: const TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 32.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final volunteer = volunteers[index];
                          return _buildVolunteerCard(context, volunteer);
                        },
                        childCount: volunteers.length,
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }

  Widget _buildAnalyticsCard(
    BuildContext context, {
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor.withOpacity(0.85),
                ),
              ),
              Icon(icon, color: textColor, size: 24),
            ],
          ),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildRegistrationForm(
    BuildContext context,
    AttendanceRepository repository,
  ) {
    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        if (provider.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(child: Text(provider.errorMessage!)),
                  ],
                ),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 4),
              ),
            );
            provider.clearError();
          });
        }

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Daily Verification Check-In',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Only registered permanent volunteers can be checked in to prevent imposters.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                
                StreamBuilder<List<PermanentVolunteer>>(
                  stream: repository.watchActivePermanentVolunteers(),
                  builder: (context, activeVolunteersSnapshot) {
                    final activeVolunteers = activeVolunteersSnapshot.data ?? [];
                    final activeVolunteerNames = activeVolunteers.map((av) => av.name).toList();

                    return RawAutocomplete<String>(
                      textEditingController: _nameController,
                      focusNode: _nameFocusNode,
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return activeVolunteerNames.where((String option) {
                          return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                        });
                      },
                      onSelected: (String selection) {
                        provider.setVolunteerName(selection);
                      },
                      fieldViewBuilder: (BuildContext context, TextEditingController fieldTextEditingController, FocusNode fieldFocusNode, VoidCallback onFieldSubmitted) {
                        return TextField(
                          controller: fieldTextEditingController,
                          focusNode: fieldFocusNode,
                          decoration: const InputDecoration(
                            labelText: 'Volunteer Full Name',
                            hintText: 'Enter name (matches registry exactly)',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                          ),
                          onChanged: (val) => provider.setVolunteerName(val),
                        );
                      },
                      optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<String> onSelected, Iterable<String> options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 4.0,
                            borderRadius: BorderRadius.circular(12),
                            color: Theme.of(context).colorScheme.surface,
                            child: Container(
                              width: MediaQuery.of(context).size.width - 64,
                              constraints: const BoxConstraints(maxHeight: 200),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final String option = options.elementAt(index);
                                  return ListTile(
                                    title: Text(option),
                                    onTap: () => onSelected(option),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Manual Time of Arrival Selection Field
                TextFormField(
                  key: ValueKey(provider.manualArrivalTime),
                  initialValue: provider.manualArrivalTime.format(context),
                  readOnly: true,
                  onTap: () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: provider.manualArrivalTime,
                    );
                    if (picked != null) {
                      provider.setManualArrivalTime(picked);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Time of Arrival',
                    hintText: 'Tap to change arrival time',
                    prefixIcon: Icon(Icons.access_time),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Requested Food Services:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),

                _buildFoodSwitch(
                  context,
                  title: 'Normal Tea',
                  subtitle: 'Includes milk & sugar',
                  value: provider.wantsNormalTea,
                  icon: Icons.local_cafe,
                  activeColor: Colors.amber.shade700,
                  onChanged: (val) => provider.setWantsNormalTea(val),
                ),
                const SizedBox(height: 6),
                _buildFoodSwitch(
                  context,
                  title: 'Green Tea',
                  subtitle: 'Sugar-free, herbal',
                  value: provider.wantsGreenTea,
                  icon: Icons.eco,
                  activeColor: Colors.green.shade700,
                  onChanged: (val) => provider.setWantsGreenTea(val),
                ),
                const SizedBox(height: 6),
                _buildFoodSwitch(
                  context,
                  title: 'Lunch Meal',
                  subtitle: 'Standard camp lunch box',
                  value: provider.wantsLunch,
                  icon: Icons.restaurant,
                  activeColor: Colors.blue.shade700,
                  onChanged: (val) => provider.setWantsLunch(val),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: provider.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.how_to_reg),
                    label: Text(
                      provider.isSubmitting ? 'Verifying & Checking In...' : 'Verify & Mark Attendance',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () async {
                      if (provider.isSubmitting) return;

                      final success = await provider.submitCheckIn(repository);
                      if (success) {
                        _nameController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                SizedBox(width: 12),
                                Text('Attendance verified and marked successfully!'),
                              ],
                            ),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFoodSwitch(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: value ? activeColor : Colors.grey, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: activeColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildVolunteerCard(BuildContext context, Volunteer volunteer) {
    final arrivalString = DateFormat('hh:mm a').format(volunteer.arrivalTime);
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 8.0, top: 12.0, bottom: 12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              child: Text(
                volunteer.name.isNotEmpty ? volunteer.name[0].toUpperCase() : 'V',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    volunteer.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        arrivalString,
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            Row(
              children: [
                if (volunteer.wantsNormalTea)
                  const _MealBadge(icon: Icons.local_cafe, color: Colors.amber),
                if (volunteer.wantsGreenTea)
                  const _MealBadge(icon: Icons.eco, color: Colors.green),
                if (volunteer.wantsLunch)
                  const _MealBadge(icon: Icons.restaurant, color: Colors.blue),
                if (!volunteer.wantsNormalTea && !volunteer.wantsGreenTea && !volunteer.wantsLunch)
                  const Text(
                    'No food',
                    style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
                  ),
              ],
            ),
            
            const SizedBox(width: 6),
            
            // Edit & Delete are only accessible if Admin Mode is active!
            if (provider.isAdminMode) ...[
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary, size: 20),
                visualDensity: VisualDensity.compact,
                onPressed: () => _showEditDialog(context, volunteer),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
                visualDensity: VisualDensity.compact,
                onPressed: () => _showDeleteConfirmation(context, volunteer),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, Volunteer volunteer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool nTea = volunteer.wantsNormalTea;
        bool gTea = volunteer.wantsGreenTea;
        bool lunch = volunteer.wantsLunch;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Food Services',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    volunteer.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  _buildModalSwitch(
                    context,
                    title: 'Normal Tea',
                    value: nTea,
                    icon: Icons.local_cafe,
                    activeColor: Colors.amber.shade700,
                    onChanged: (val) => setModalState(() => nTea = val),
                  ),
                  const SizedBox(height: 8),
                  _buildModalSwitch(
                    context,
                    title: 'Green Tea',
                    value: gTea,
                    icon: Icons.eco,
                    activeColor: Colors.green.shade700,
                    onChanged: (val) => setModalState(() => gTea = val),
                  ),
                  const SizedBox(height: 8),
                  _buildModalSwitch(
                    context,
                    title: 'Lunch Meal',
                    value: lunch,
                    icon: Icons.restaurant,
                    activeColor: Colors.blue.shade700,
                    onChanged: (val) => setModalState(() => lunch = val),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'Save Changes',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        final repository = Provider.of<AttendanceRepository>(context, listen: false);
                        await repository.updateVolunteerFood(
                          id: volunteer.id,
                          wantsNormalTea: nTea,
                          wantsGreenTea: gTea,
                          wantsLunch: lunch,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_outline, color: Colors.white),
                                const SizedBox(width: 12),
                                Expanded(child: Text("Updated ${volunteer.name}'s food preferences.")),
                              ],
                            ),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, Volunteer volunteer) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 12),
              const Text('Remove Attendee?'),
            ],
          ),
          content: Text(
            "Are you sure you want to completely remove '${volunteer.name}' from today's attendance list?\n\nThis will undo their check-in and delete all their tea/lunch preferences.",
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final repository = Provider.of<AttendanceRepository>(context, listen: false);
                await repository.deleteVolunteer(volunteer.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.delete_forever, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text("Removed ${volunteer.name} from attendance.")),
                      ],
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildModalSwitch(
    BuildContext context, {
    required String title,
    required bool value,
    required IconData icon,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: value ? activeColor : Colors.grey, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Switch(
            value: value,
            activeColor: activeColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// ==========================================
/// TAB 2: VOLUNTEER REGISTRY TAB (MASTER)
/// ==========================================
class VolunteerRegistryTab extends StatefulWidget {
  const VolunteerRegistryTab({super.key});

  @override
  State<VolunteerRegistryTab> createState() => _VolunteerRegistryTabState();
}

class _VolunteerRegistryTabState extends State<VolunteerRegistryTab> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _registerController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _registerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = Provider.of<AttendanceRepository>(context, listen: false);

    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Column(
            children: [
              // Search and Filter Section
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search Permanent Registry',
                        hintText: 'Search volunteers by name...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: provider.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) => provider.setSearchQuery(val),
                    ),
                    if (provider.isAdminMode) ...[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text(
                          'Show Inactive / Archived Volunteers',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text(
                          'View and manage volunteers removed from service.',
                          style: TextStyle(fontSize: 11),
                        ),
                        value: provider.showArchived,
                        onChanged: (val) => provider.setShowArchived(val),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              icon: const Icon(Icons.file_upload, size: 20),
                              label: const Text(
                                'Import Excel',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              onPressed: () async {
                                try {
                                  final msg = await provider.importFromExcel(repository);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(msg),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Import Failed: $e'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              icon: const Icon(Icons.file_download, size: 20),
                              label: const Text(
                                'Export Excel',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              onPressed: () async {
                                try {
                                  final msg = await provider.exportToExcel(repository);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(msg),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Export Failed: $e'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Registry Master List View
              Expanded(
                child: StreamBuilder<List<PermanentVolunteerWithStats>>(
                  stream: repository.watchPermanentVolunteersWithStats(),
                  builder: (context, snapshot) {
                    final fullList = snapshot.data ?? [];
                    final query = provider.searchQuery.toLowerCase().trim();

                    // Filter list by active vs inactive status
                    final statusList = fullList
                        .where((p) => p.volunteer.isActive == !provider.showArchived)
                        .toList();

                    // Filter list by search query case-insensitively
                    final filteredList = query.isEmpty
                        ? statusList
                        : statusList
                            .where((p) => p.volunteer.name.toLowerCase().contains(query))
                            .toList();

                    if (fullList.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.assignment_ind_outlined, size: 64, color: Colors.grey),
                              const SizedBox(height: 16),
                              const Text(
                                'Registry is empty.',
                                style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                provider.isAdminMode
                                    ? 'Tap the "+" button below to register permanent volunteers.'
                                    : 'Log in as Admin (top lock icon) to add permanent volunteers.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (filteredList.isEmpty) {
                      return Center(
                        child: Text(
                          query.isNotEmpty
                              ? 'No registered volunteers match your search.'
                              : (provider.showArchived
                                  ? 'No inactive / archived volunteers in the registry.'
                                  : 'No active registered volunteers in the registry.'),
                          style: const TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 85.0),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return RegistryCardWidget(
                          item: item,
                          provider: provider,
                          repository: repository,
                          onEdit: () => _showEditRegistryDialog(context, item, provider, repository),
                          onArchive: () => _showArchiveRegistryConfirmation(context, item, repository),
                          onRestore: () async {
                            await repository.restorePermanentVolunteer(item.volunteer.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.restore, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text("Restored '${item.volunteer.name}' to Active Status.")),
                                  ],
                                ),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          onDelete: () => _showRemoveRegistryConfirmation(context, item, repository),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: provider.isAdminMode
              ? FloatingActionButton.extended(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Register Volunteer'),
                  onPressed: () => _showAddRegistryDialog(context, provider, repository),
                )
              : null,
        );
      },
    );
  }

  Widget _buildDialogTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDialogDatePicker(
    BuildContext context,
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.calendar_today),
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        onTap: () async {
          DateTime? initialDate;
          if (controller.text.isNotEmpty) {
            try {
              initialDate = DateTime.parse(controller.text);
            } catch (_) {}
          }
          initialDate ??= DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: initialDate,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            final formatted = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
            controller.text = formatted;
          }
        },
      ),
    );
  }

  void _showAddRegistryDialog(
    BuildContext context,
    AttendanceProvider provider,
    AttendanceRepository repository,
  ) {
    final nameController = TextEditingController();
    final genderController = TextEditingController();
    final ageController = TextEditingController();
    final centerController = TextEditingController();
    final familyController = TextEditingController();
    final phoneController = TextEditingController();
    final shirtController = TextEditingController();
    final typeController = TextEditingController();
    final startDateController = TextEditingController();
    final dobController = TextEditingController();
    final locationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.person_add_alt, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Add to Registry'),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Register a volunteer permanently with their complete profile.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  _buildDialogTextField(nameController, 'Volunteer Full Name *', Icons.person_outline),
                  _buildDialogTextField(genderController, 'Gender', Icons.face),
                  _buildDialogTextField(ageController, 'Age', Icons.calendar_today_outlined, keyboardType: TextInputType.number),
                  _buildDialogTextField(centerController, 'Center', Icons.business_outlined),
                  _buildDialogTextField(familyController, 'Family', Icons.family_restroom_outlined),
                  _buildDialogTextField(phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
                  _buildDialogTextField(shirtController, 'Shirt Size', Icons.checkroom_outlined),
                  _buildDialogTextField(typeController, 'Participant Type', Icons.badge_outlined),
                  _buildDialogDatePicker(context, startDateController, 'Service Start Date', Icons.date_range_outlined),
                  _buildDialogDatePicker(context, dobController, 'Date of Birth (DOB)', Icons.cake_outlined),
                  _buildDialogTextField(locationController, 'Location (Address)', Icons.location_on_outlined, maxLines: 2),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Volunteer Name is required.'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                  return;
                }

                provider.setNewPermanentName(name);
                provider.setGender(genderController.text.trim());
                provider.setAge(ageController.text.trim());
                provider.setCenter(centerController.text.trim());
                provider.setFamily(familyController.text.trim());
                provider.setPhone(phoneController.text.trim());
                provider.setShirtSize(shirtController.text.trim());
                provider.setParticipantType(typeController.text.trim());
                provider.setServiceStartDate(startDateController.text.trim());
                provider.setDob(dobController.text.trim());
                provider.setLocation(locationController.text.trim());

                final success = await provider.submitPermanentRegistration(repository);
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Volunteer successfully added to Permanent Registry!'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage ?? 'Failed to register volunteer.'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  provider.clearError();
                }
              },
              child: const Text('Register'),
            ),
          ],
        );
      },
    );
  }

  void _showEditRegistryDialog(
    BuildContext context,
    PermanentVolunteerWithStats item,
    AttendanceProvider provider,
    AttendanceRepository repository,
  ) {
    final v = item.volunteer;
    final nameController = TextEditingController(text: v.name);
    final genderController = TextEditingController(text: v.gender ?? '');
    final ageController = TextEditingController(text: v.age ?? '');
    final centerController = TextEditingController(text: v.center ?? '');
    final familyController = TextEditingController(text: v.family ?? '');
    final phoneController = TextEditingController(text: v.phone ?? '');
    final shirtController = TextEditingController(text: v.shirtSize ?? '');
    final typeController = TextEditingController(text: v.participantType ?? '');
    final startDateController = TextEditingController(text: v.serviceStartDate ?? '');
    final dobController = TextEditingController(text: v.dob ?? '');
    final locationController = TextEditingController(text: v.location ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.edit_note_outlined, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Edit Profile'),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField(nameController, 'Volunteer Full Name *', Icons.person_outline),
                  _buildDialogTextField(genderController, 'Gender', Icons.face),
                  _buildDialogTextField(ageController, 'Age', Icons.calendar_today_outlined, keyboardType: TextInputType.number),
                  _buildDialogTextField(centerController, 'Center', Icons.business_outlined),
                  _buildDialogTextField(familyController, 'Family', Icons.family_restroom_outlined),
                  _buildDialogTextField(phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
                  _buildDialogTextField(shirtController, 'Shirt Size', Icons.checkroom_outlined),
                  _buildDialogTextField(typeController, 'Participant Type', Icons.badge_outlined),
                  _buildDialogDatePicker(context, startDateController, 'Service Start Date', Icons.date_range_outlined),
                  _buildDialogDatePicker(context, dobController, 'Date of Birth (DOB)', Icons.cake_outlined),
                  _buildDialogTextField(locationController, 'Location (Address)', Icons.location_on_outlined, maxLines: 2),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Volunteer Name is required.'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                  return;
                }

                final success = await provider.submitPermanentUpdate(
                  repository: repository,
                  id: v.id,
                  name: name,
                  gender: genderController.text,
                  age: ageController.text,
                  center: centerController.text,
                  family: familyController.text,
                  phone: phoneController.text,
                  shirtSize: shirtController.text,
                  participantType: typeController.text,
                  serviceStartDate: startDateController.text,
                  dob: dobController.text,
                  location: locationController.text,
                );

                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Profile successfully updated!'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage ?? 'Failed to update profile.'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  provider.clearError();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showArchiveRegistryConfirmation(
    BuildContext context,
    PermanentVolunteerWithStats item,
    AttendanceRepository repository,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.archive_outlined, color: Colors.amber),
              const SizedBox(width: 12),
              const Text('Archive Volunteer?'),
            ],
          ),
          content: RichText(
            text: TextSpan(
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 14),
              children: [
                const TextSpan(text: "Are you sure you want to archive "),
                TextSpan(
                  text: "'${item.volunteer.name}'",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: "?\n\n"),
                const TextSpan(
                  text: 'This will block them from daily check-ins today, but preserves 100% of their historical attendance logs for managers to review.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await repository.archivePermanentVolunteer(item.volunteer.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.archive_outlined, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text("Archived '${item.volunteer.name}'. Historical logs preserved.")),
                      ],
                    ),
                    backgroundColor: Colors.amber.shade800,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );
  }

  void _showRemoveRegistryConfirmation(
    BuildContext context,
    PermanentVolunteerWithStats item,
    AttendanceRepository repository,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.dangerous_outlined, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 12),
              const Text('Remove Volunteer?'),
            ],
          ),
          content: RichText(
            text: TextSpan(
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 14),
              children: [
                const TextSpan(text: 'Are you sure you want to permanently delete '),
                TextSpan(
                  text: "'${item.volunteer.name}'",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: ' from the registry?\n\n'),
                const TextSpan(
                  text: 'WARNING: This will completely delete their registry card AND ALL their historical check-in and food attendance data from the database. This action is permanent.',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await repository.deletePermanentVolunteer(item.volunteer.id, item.volunteer.name);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.delete_forever, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text("Successfully deleted '${item.volunteer.name}' and all their attendance history.")),
                      ],
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Delete Permanently'),
            ),
          ],
        );
      },
    );
  }
}

class _MealBadge extends StatelessWidget {
  final IconData icon;
  final MaterialColor color;

  const _MealBadge({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        color: color.shade50,
        shape: BoxShape.circle,
        border: Border.all(color: color.shade200, width: 1),
      ),
      padding: const EdgeInsets.all(6),
      child: Icon(icon, color: color.shade700, size: 16),
    );
  }
}

class RegistryCardWidget extends StatefulWidget {
  final PermanentVolunteerWithStats item;
  final AttendanceProvider provider;
  final AttendanceRepository repository;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const RegistryCardWidget({
    Key? key,
    required this.item,
    required this.provider,
    required this.repository,
    required this.onEdit,
    required this.onArchive,
    required this.onRestore,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<RegistryCardWidget> createState() => _RegistryCardWidgetState();
}

class _RegistryCardWidgetState extends State<RegistryCardWidget> {
  bool _isExpanded = false;

  Widget _buildDetailRow(BuildContext context, String label, String value, IconData icon) {
    final hasValue = value.isNotEmpty && value != 'Not Specified';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              hasValue ? value : 'Not Specified',
              style: TextStyle(
                fontSize: 13,
                color: hasValue ? null : Colors.grey.shade500,
                fontStyle: hasValue ? null : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.item.volunteer.isActive;
    final volunteer = widget.item.volunteer;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isActive
                        ? Theme.of(context).colorScheme.secondaryContainer
                        : Colors.grey.shade300,
                    foregroundColor: isActive
                        ? Theme.of(context).colorScheme.onSecondaryContainer
                        : Colors.grey.shade700,
                    child: Text(
                      volunteer.name.isNotEmpty ? volunteer.name[0].toUpperCase() : 'V',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          volunteer.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isActive ? null : Colors.grey,
                            decoration: isActive ? null : TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: isActive ? Theme.of(context).colorScheme.primary : Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Attended: ${widget.item.attendedCount}',
                              style: TextStyle(
                                color: isActive ? Theme.of(context).colorScheme.primary : Colors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.cancel_outlined, color: isActive ? Theme.of(context).colorScheme.error : Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Absent: ${widget.item.absentCount}',
                              style: TextStyle(
                                color: isActive ? Theme.of(context).colorScheme.error : Colors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
              
              if (_isExpanded) ...[
                const Divider(height: 24),
                _buildDetailRow(context, 'Gender', volunteer.gender ?? '', Icons.face),
                _buildDetailRow(context, 'Age', volunteer.age ?? '', Icons.calendar_today_outlined),
                _buildDetailRow(context, 'Center', volunteer.center ?? '', Icons.business_outlined),
                _buildDetailRow(context, 'Family', volunteer.family ?? '', Icons.family_restroom_outlined),
                _buildDetailRow(context, 'Phone Number', volunteer.phone ?? '', Icons.phone_outlined),
                _buildDetailRow(context, 'Shirt Size', volunteer.shirtSize ?? '', Icons.checkroom_outlined),
                _buildDetailRow(context, 'Participant Type', volunteer.participantType ?? '', Icons.badge_outlined),
                _buildDetailRow(context, 'Service Start Date', volunteer.serviceStartDate ?? '', Icons.date_range_outlined),
                _buildDetailRow(context, 'DOB', volunteer.dob ?? '', Icons.cake_outlined),
                _buildDetailRow(context, 'Location', volunteer.location ?? '', Icons.location_on_outlined),
                
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.provider.isAdminMode) ...[
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Edit Profile'),
                        onPressed: widget.onEdit,
                      ),
                      const SizedBox(width: 8),
                      if (isActive)
                        TextButton.icon(
                          icon: const Icon(Icons.archive_outlined, color: Colors.amber, size: 18),
                          label: const Text('Archive', style: TextStyle(color: Colors.amber)),
                          onPressed: widget.onArchive,
                        )
                      else ...[
                        TextButton.icon(
                          icon: const Icon(Icons.settings_backup_restore, color: Colors.green, size: 18),
                          label: const Text('Restore', style: TextStyle(color: Colors.green)),
                          onPressed: widget.onRestore,
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.delete_forever, color: Colors.red, size: 18),
                          label: const Text('Delete', style: TextStyle(color: Colors.red)),
                          onPressed: widget.onDelete,
                        ),
                      ]
                    ]
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
