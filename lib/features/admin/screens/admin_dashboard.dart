import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/guards/admin_guard.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/storage_service.dart';

class AdminDashboard extends StatefulWidget {
  final String userId;

  const AdminDashboard({super.key, required this.userId});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _databaseService = DatabaseService();
  final _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdminGuard(
      userId: widget.userId,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF002147)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                color: Color(0xFF002147),
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'SEJULINK Admin',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF002147),
                  fontFamily: 'Lexend',
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(49),
            child: Column(
              children: [
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF002147),
                  unselectedLabelColor: const Color(0xFF999999),
                  indicatorColor: const Color(0xFF10b981),
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                  tabs: const [
                    Tab(text: 'Verifications'),
                    Tab(text: 'All Listings'),
                  ],
                ),
                Container(color: const Color(0xFFE8ECEF), height: 1),
              ],
            ),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _VerificationsTab(
              databaseService: _databaseService,
              storageService: _storageService,
            ),
            _AllListingsTab(databaseService: _databaseService),
          ],
        ),
      ),
    );
  }
}

// ==================== VERIFICATIONS TAB ====================

class _VerificationsTab extends StatelessWidget {
  final DatabaseService databaseService;
  final StorageService storageService;

  const _VerificationsTab({
    required this.databaseService,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('isVerificationPending', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF10b981)),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Color(0xFFC1CCCC),
                ),
                const SizedBox(height: 12),
                Text(
                  'Error loading verifications',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          );
        }

        final pendingVerifications = snapshot.data?.docs ?? [];

        if (pendingVerifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.verified_user,
                  size: 48,
                  color: Color(0xFFC1CCCC),
                ),
                const SizedBox(height: 12),
                Text(
                  'No pending verifications',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'All users are verified',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF999999),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: pendingVerifications.length,
          itemBuilder: (context, index) {
            final userData =
                pendingVerifications[index].data() as Map<String, dynamic>;
            final userId = pendingVerifications[index].id;

            return _VerificationCard(
              userId: userId,
              userName: userData['name'] ?? 'Unknown User',
              userEmail: userData['email'] ?? '',
              idCardUrl: userData['idCardUrl'] ?? '',
              onApprove: () => _approveVerification(context, userId),
              onReject: () =>
                  _rejectVerification(context, userId, userData['idCardUrl']),
            );
          },
        );
      },
    );
  }

  Future<void> _approveVerification(BuildContext context, String userId) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'isVerified': true,
        'isVerificationPending': false,
        'verifiedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User verified successfully!'),
            backgroundColor: Color(0xFF10b981),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _rejectVerification(
    BuildContext context,
    String userId,
    String? idCardUrl,
  ) async {
    try {
      // Delete ID card from storage
      if (idCardUrl != null && idCardUrl.isNotEmpty) {
        await storageService.deleteIDCard(idCardUrl);
      }

      // Update user document
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'isVerified': false,
        'isVerificationPending': false,
        'idCardUrl': FieldValue.delete(),
        'rejectedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification rejected. User can re-upload.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

class _VerificationCard extends StatelessWidget {
  final String userId;
  final String userName;
  final String userEmail;
  final String idCardUrl;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _VerificationCard({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.idCardUrl,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF5F7F8),
                ),
                child: const Center(
                  child: Icon(Icons.person, color: Color(0xFF999999), size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF002147),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userEmail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF999999),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ID Card Preview
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => Dialog(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        idCardUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: const Color(0xFFF5F7F8),
                            child: const Center(
                              child: Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Color(0xFFC1CCCC),
                              ),
                            ),
                          );
                        },
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              );
            },
            child: Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFF5F7F8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  idCardUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 48,
                        color: Color(0xFFC1CCCC),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10b981),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Approve',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onReject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cancel, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Reject',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== ALL LISTINGS TAB ====================

class _AllListingsTab extends StatelessWidget {
  final DatabaseService databaseService;

  const _AllListingsTab({required this.databaseService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('listings')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF10b981)),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Color(0xFFC1CCCC),
                ),
                const SizedBox(height: 12),
                Text(
                  'Error loading listings',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          );
        }

        final listings = snapshot.data?.docs ?? [];

        if (listings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 48,
                  color: Color(0xFFC1CCCC),
                ),
                const SizedBox(height: 12),
                Text(
                  'No listings found',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: listings.length,
          itemBuilder: (context, index) {
            final listingData = listings[index].data() as Map<String, dynamic>;
            final listingId = listings[index].id;

            return _ListingCard(
              listingId: listingId,
              title: listingData['title'] ?? 'Unknown Item',
              price: listingData['price'] ?? 0,
              category: listingData['category'] ?? 'Other',
              condition: listingData['condition'] ?? 'Used',
              imageUrl: (listingData['imageUrls'] as List?)?.isNotEmpty == true
                  ? (listingData['imageUrls'] as List).first
                  : null,
              onDelete: () => _deleteListing(context, listingId),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteListing(BuildContext context, String listingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: const Text(
          'Are you sure you want to delete this listing? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await databaseService.deleteItem(listingId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Listing deleted successfully'),
            backgroundColor: Color(0xFF002147),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

class _ListingCard extends StatelessWidget {
  final String listingId;
  final String title;
  final int price;
  final String category;
  final String condition;
  final String? imageUrl;
  final VoidCallback onDelete;

  const _ListingCard({
    required this.listingId,
    required this.title,
    required this.price,
    required this.category,
    required this.condition,
    this.imageUrl,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 1),
      ),
      child: Row(
        children: [
          // Thumbnail
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFF5F7F8),
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_outlined,
                            color: Color(0xFFC1CCCC),
                            size: 28,
                          ),
                        );
                      },
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: Color(0xFFC1CCCC),
                      size: 28,
                    ),
                  ),
          ),

          const SizedBox(width: 12),

          // Item Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF002147),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '₹$price',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF10b981),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$category • $condition',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF999999),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Delete Button
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 24),
          ),
        ],
      ),
    );
  }
}
