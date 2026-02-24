import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'farmer_detail_screen.dart';
import 'farmer_form_screen.dart';
import 'farmer_model.dart';
import 'farmer_select_screen.dart';
import 'farmer_service.dart';

class FarmerListScreen extends StatefulWidget {
  const FarmerListScreen({super.key});

  @override
  State<FarmerListScreen> createState() => _FarmerListScreenState();
}

class _FarmerListScreenState extends State<FarmerListScreen> {
  // Full list from API
  List<Farmer> _allFarmers = [];
  // Filtered list shown in UI
  List<Farmer> _filteredFarmers = [];
  // Loading and error
  bool _isLoading = false;
  Object? _error;

  // Search text
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initially do NOT load; list should be empty.
    // We will load from API only when user types enough characters.
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmers() async {
    // If already loaded once, just return.
    if (_allFarmers.isNotEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await FarmerService.listFarmers();
      setState(() {
        _allFarmers = list;
      });
    } catch (e) {
      setState(() {
        _error = e;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refresh() async {
    // Explicit refresh: reload from API and re‑apply filter.
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await FarmerService.listFarmers();
      _allFarmers = list;
      _applyFilter(_searchController.text);
    } catch (e) {
      _error = e;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSearchChanged() async {
    final query = _searchController.text.trim();
    final isPhone = RegExp(r'^[0-9]+$').hasMatch(query);

    // Determine required length
    int requiredLength;
    if (isPhone) {
      // Phone: always require at least 4 digits
      requiredLength = 4;
    } else {
      // Name: if the (eventual) farmer name length < 4, show after 3 chars,
      // but we don't know length yet; implement rule as:
      // - for any name, if user typed >= 4 chars => allow search
      // - for very short names (<=3 chars), user will type full name anyway,
      //   so showing at 3 chars is covered.
      requiredLength = 3;
    }

    if (query.length < requiredLength) {
      // Not enough characters: show empty list and do NOT hit API.
      setState(() {
        _filteredFarmers = [];
      });
      return;
    }

    // We have enough characters, ensure data loaded once
    if (_allFarmers.isEmpty && !_isLoading) {
      await _loadFarmers();
    }

    _applyFilter(query);
  }

  void _applyFilter(String query) {
    final q = query.toLowerCase();
    final isPhone = RegExp(r'^[0-9]+$').hasMatch(q);

    List<Farmer> result;
    if (isPhone) {
      // Filter by phone number containing query
      result = _allFarmers
          .where((f) => f.contactNo.toLowerCase().contains(q))
          .toList();
    } else {
      // Filter by farmer name containing query
      result = _allFarmers
          .where((f) => f.farmerName.toLowerCase().contains(q))
          .toList();
    }

    setState(() {
      _filteredFarmers = result;
    });
  }

  Future<void> _deleteFarmer(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Farmer'),
        content: const Text('Are you sure you want to delete this farmer?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await FarmerService.deleteFarmer(id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Farmer deleted successfully')),
        );
        // Remove from local lists and re‑filter
        setState(() {
          _allFarmers.removeWhere((f) => f.id == id);
          _applyFilter(_searchController.text);
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final farmers = _filteredFarmers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmers',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_search, color: Colors.white),
            tooltip: 'Find Farmer',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FarmerSelectScreen()),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FarmerFormScreen()),
          );
          if (result == true) {
            await _refresh();
          }
        },
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search by name or phone',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.text,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: Builder(
                builder: (context) {
                  if (_isLoading && _allFarmers.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_error != null && _allFarmers.isEmpty) {
                    return ListView(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: AppTheme.errorColor),
                              const SizedBox(height: 12),
                              Text('Error: $_error',
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                  onPressed: _refresh,
                                  child: const Text('Retry')),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  if (_searchController.text.trim().isEmpty ||
                      farmers.isEmpty) {
                    // No search or no result: show empty state.
                    return ListView(
                      children: [
                        SizedBox(
                          height:
                          MediaQuery.of(context).size.height * 0.5,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.person_off,
                                    size: 64,
                                    color: AppTheme.textSecondary),
                                SizedBox(height: 12),
                                Text('No farmers to show',
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: AppTheme.textSecondary)),
                                SizedBox(height: 8),
                                Text(
                                  'Type at least 4 letters or phone digits to search.\n'
                                      'For very short names, 3 letters are enough.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: farmers.length,
                    itemBuilder: (context, index) {
                      final farmer = farmers[index];
                      return _FarmerCard(
                        farmer: farmer,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    FarmerDetailScreen(farmerId: farmer.id!)),
                          );
                          if (result == true) {
                            await _refresh();
                          }
                        },
                        onEdit: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    FarmerFormScreen(farmer: farmer)),
                          );
                          if (result == true) {
                            await _refresh();
                          }
                        },
                        onDelete: () => _deleteFarmer(farmer.id!),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FarmerCard extends StatelessWidget {
  final Farmer farmer;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _FarmerCard({
    required this.farmer,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: AppTheme.cardDecoration,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: Text(
                      farmer.farmerName.isNotEmpty
                          ? farmer.farmerName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(farmer.farmerName,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 2),
                        Text(
                          '${farmer.farmerVillage}, ${farmer.farmerTaluka}',
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: AppTheme.errorColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _InfoChip(
                      icon: Icons.grid_view, label: farmer.clusterName),
                  const SizedBox(width: 8),
                  _InfoChip(
                      icon: Icons.landscape,
                      label: '${farmer.acreage} acres'),
                  const SizedBox(width: 8),
                  _InfoChip(
                      icon: Icons.park,
                      label: '${farmer.totalPlantationCount} plants'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
