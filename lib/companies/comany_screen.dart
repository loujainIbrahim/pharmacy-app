import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/dioHelper.dart';
import 'bloc/comany_cubit.dart';

class ShowCompaniesScreen extends StatefulWidget {
  @override
  _ShowCompaniesScreenState createState() => _ShowCompaniesScreenState();
}

class _ShowCompaniesScreenState extends State<ShowCompaniesScreen> {
  late ComanyCubit _comanyCubit;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _filterController =
      TextEditingController(); // For filter dialog

  @override
  void initState() {
    super.initState();
    DioHelper.init();
    _comanyCubit = ComanyCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _comanyCubit.loadJsonData();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _comanyCubit.fetchMoreCompanies(
        search: _searchController.text,
        filter: _comanyCubit.currentFilter, // Pass current filter
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _filterController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _comanyCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Companies',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade800,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
            BlocBuilder<ComanyCubit, ComanyState>(
              builder: (context, state) {
                if (_comanyCubit.currentFilter != null) {
                  return IconButton(
                    icon: Icon(Icons.clear),
                    onPressed: () => _comanyCubit.clearFilter(),
                  );
                }
                return SizedBox.shrink();
              },
            ),
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () => _comanyCubit.loadJsonData(reset: true),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search companies...',
                    prefixIcon: Icon(Icons.search, color: Colors.teal),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    _comanyCubit.currentPage = 1; // Reset page
                    _comanyCubit.loadJsonData(
                      reset: true,
                      search: value,
                      filter: _comanyCubit.currentFilter, // Keep current filter
                    );
                  },
                ),
              ),
            ),
            BlocBuilder<ComanyCubit, ComanyState>(
              builder: (context, state) {
                if (_comanyCubit.currentFilter != null) {
                  // Parse the filter to show a better message
                  String filterDisplay = _comanyCubit.currentFilter!;
                  try {
                    final filterMap = jsonDecode(_comanyCubit.currentFilter!);
                    if (filterMap is Map<String, dynamic>) {
                      final key = filterMap.keys.first;
                      final value = filterMap[key];
                      filterDisplay = '$key: $value';
                    }
                  } catch (e) {
                    // If parsing fails, use the raw filter
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Chip(
                          label: Text('Filter: $filterDisplay'),
                          onDeleted: () => _comanyCubit.clearFilter(),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox.shrink();
              },
            ),            Expanded(
              child: BlocBuilder<ComanyCubit, ComanyState>(
                builder: (context, state) {
                  if (state is CompanyLoadingState &&
                      _comanyCubit.companies!.isEmpty) {
                    return Center(child: CircularProgressIndicator());
                  } else if (state is CompanyErrorState) {
                    return Center(child: Text('Error: ${state.error}'));
                  } else if (state is CompanySuccessState ||
                      _comanyCubit.companies!.isNotEmpty) {
                    return _buildCompaniesList();
                  }
                  return Center(child: Text('No companies found'));
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.add),
          onPressed: () => _showAddCompanyDialog(context),
        ),
      ),
    );
  }

  Widget _buildCompaniesList() {
    return RefreshIndicator(
      onRefresh: () async => _comanyCubit.loadJsonData(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        itemCount:
            _comanyCubit.companies!.length +
            (_comanyCubit.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _comanyCubit.companies!.length) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final company = _comanyCubit.companies![index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CompanyDetailScreen(
                    id: _comanyCubit.companies![index].id!,
                  ),
                ),
              );
            },
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Icon(Icons.business),
                title: Text(company.name ?? 'No name'),
                subtitle: Text(company.email ?? ''),
                trailing: Icon(Icons.chevron_right),
              ),
            ),
          );
        },
      ),
    );
  }
  void _showFilterDialog(BuildContext context) {
    String selectedField = 'name';
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filter Companies'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedField,
              items: [
                DropdownMenuItem(value: 'name', child: Text('Name')),
                DropdownMenuItem(value: 'email', child: Text('Email')),
                DropdownMenuItem(value: 'phone', child: Text('Phone')),
                DropdownMenuItem(value: 'address', child: Text('Address')),
              ],
              onChanged: (value) {
                if (value != null) {
                  selectedField = value;
                }
              },
              decoration: InputDecoration(labelText: 'Filter Field'),
            ),
            SizedBox(height: 10),
            TextField(
              controller: valueController,
              decoration: InputDecoration(
                labelText: 'Filter Value',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (valueController.text.isNotEmpty) {
                // Create proper JSON filter
                final filter = '{"$selectedField":"${valueController.text}"}';
                _comanyCubit.applyFilter(filter);
                Navigator.pop(context);
              }
            },
            child: Text('Apply Filter'),
          ),
        ],
      ),
    );
  }
  void _showAddCompanyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add New Company'),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(labelText: 'Company Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Implement add company logic
              Navigator.pop(context);
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}

class CompanyDetailScreen extends StatefulWidget {
  final int id;
  const CompanyDetailScreen({required this.id});

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ComanyCubit()..loadDetailsCompanyData(widget.id),
      child: BlocConsumer<ComanyCubit, ComanyState>(
        listener: (context, state) {},
        builder: (context, state) {
          if (state is DetailsCompanySuccessState) {
            final company = state.detailsCompany!.data;
            return Scaffold(
              appBar: AppBar(
                title: Text('Company Details'),
                backgroundColor: Colors.teal,
              ),
              body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Icon(Icons.business, size: 60, color: Colors.teal),
                    ),
                    SizedBox(height: 20),
                    Center(
                      child: Text(
                        company.name ?? 'No name',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    _buildDetailRow(
                      'Contact',
                      company.contactPerson ?? 'N/A',
                      Icons.person,
                    ),
                    _buildDetailRow(
                      'Phone',
                      company.phone ?? 'N/A',
                      Icons.phone,
                    ),
                    _buildDetailRow(
                      'Email',
                      company.email ?? 'N/A',
                      Icons.email,
                    ),
                    _buildDetailRow(
                      'Address',
                      company.address ?? 'N/A',
                      Icons.location_on,
                    ),
                  ],
                ),
              ),
            );
          } else if (state is DetailsCompanyLoadingState) {
            return Center(child: CircularProgressIndicator());
          } else if (state is DetailsCompanyErrorState) {
            return Scaffold(body: Center(child: Text(state.error)));
          } else {
            return Container();
          }
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
