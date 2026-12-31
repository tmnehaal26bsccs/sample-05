import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({
    super.key,
    this.viewerId = 'user-family-1',
    this.revieweeId = 'user-sitter-1',
  });

  final String viewerId;
  final String revieweeId;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final List<Review> _reviews = [
    Review(
      id: 'rev-seed-1',
      sitRequestId: 'sit-past-1',
      reviewerId: 'user-family-2',
      revieweeId: 'user-sitter-1',
      rating: 5,
      comment: 'Took wonderful care of our plants and kept us updated daily.',
      createdAt: DateTime(2026, 11, 20),
    ),
  ];

  final _commentController = TextEditingController();
  int _selectedRating = 5;
  late String _selectedSitId = SeedData.sitRequests.first.id;
  String? _feedback;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  bool _alreadyReviewed(String sitId) => _reviews.any(
        (r) => r.sitRequestId == sitId && r.reviewerId == widget.viewerId,
      );

  void _submitReview() {
    if (_alreadyReviewed(_selectedSitId)) {
      setState(
        () => _feedback =
            'Duplicate prevented: you have already left a review for this sit.',
      );
      return;
    }

    setState(() {
      _reviews.insert(
        0,
        Review(
          id: 'rev-${DateTime.now().microsecondsSinceEpoch}',
          sitRequestId: _selectedSitId,
          reviewerId: widget.viewerId,
          revieweeId: widget.revieweeId,
          rating: _selectedRating,
          comment: _commentController.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      _commentController.clear();
      _feedback = 'Review submitted.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final relevant =
        _reviews.where((r) => r.revieweeId == widget.revieweeId).toList();
    final avgRating = relevant.isEmpty
        ? 0.0
        : relevant.fold<int>(0, (sum, r) => sum + r.rating) / relevant.length;
    final completedSits = relevant.length;
    final alreadySubmitted = _alreadyReviewed(_selectedSitId);

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews & Ratings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(
                  'Average Rating: ${avgRating.toStringAsFixed(1)} / 5.0',
                ),
                subtitle: Text('Completed sits reviewed: $completedSits'),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedSitId,
              decoration: const InputDecoration(
                labelText: 'Completed Sit',
                border: OutlineInputBorder(),
              ),
              items: SeedData.sitRequests
                  .map(
                    (s) => DropdownMenuItem(value: s.id, child: Text(s.title)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedSitId = v);
              },
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _selectedRating,
              decoration: const InputDecoration(
                labelText: 'Rating (1–5)',
                border: OutlineInputBorder(),
              ),
              items: [5, 4, 3, 2, 1]
                  .map((r) => DropdownMenuItem(value: r, child: Text('$r stars')))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedRating = v);
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Comment',
                border: OutlineInputBorder(),
              ),
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 8),
              Text(_feedback!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: alreadySubmitted ? null : _submitReview,
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(
                alreadySubmitted ? 'Already Reviewed' : 'Submit Review',
              ),
            ),
            const SizedBox(height: 16),
            ...relevant.map(
              (r) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${r.rating}')),
                  title: Text('${r.rating} / 5 stars'),
                  subtitle: Text(
                    '${r.comment.isEmpty ? 'No comment' : r.comment}\nBy ${r.reviewerId}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
