import 'package:flutter/material.dart';

class GalleryScreen extends StatefulWidget {
  final String partyId;

  const GalleryScreen({super.key, required this.partyId});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _photos = [];

  // Mock data - random party pictures
  final List<Map<String, dynamic>> mockPhotos = [
    {
      'id': '1',
      'url':
          'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800',
      'likes': 42,
      'uploadedBy': 'John Doe',
    },
    {
      'id': '2',
      'url':
          'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=800',
      'likes': 67,
      'uploadedBy': 'Jane Smith',
    },
    {
      'id': '3',
      'url':
          'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?w=800',
      'likes': 89,
      'uploadedBy': 'Mike Johnson',
    },
    {
      'id': '4',
      'url':
          'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800',
      'likes': 124,
      'uploadedBy': 'Sarah Williams',
    },
    {
      'id': '5',
      'url':
          'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800',
      'likes': 56,
      'uploadedBy': 'Chris Brown',
    },
    {
      'id': '6',
      'url':
          'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?w=800',
      'likes': 78,
      'uploadedBy': 'Emma Davis',
    },
    {
      'id': '7',
      'url':
          'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800',
      'likes': 91,
      'uploadedBy': 'Alex Martinez',
    },
    {
      'id': '8',
      'url':
          'https://images.unsplash.com/photo-1429962714451-bb934ecdc4ec?w=800',
      'likes': 103,
      'uploadedBy': 'Lisa Anderson',
    },
    {
      'id': '9',
      'url':
          'https://images.unsplash.com/photo-1504196606672-aef5c9cefc92?w=800',
      'likes': 145,
      'uploadedBy': 'Tom Wilson',
    },
    {
      'id': '10',
      'url':
          'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800',
      'likes': 67,
      'uploadedBy': 'Rachel Green',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate loading delay
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _photos = mockPhotos;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading photos...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Party Gallery'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPhotos),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPhotos,
        child: GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.75,
          ),
          itemCount: _photos.length,
          itemBuilder: (context, index) {
            final photo = _photos[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  // Handle photo tap
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Viewing photo by ${photo['uploadedBy']}'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Image.network(
                        photo['url'],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.error, color: Colors.red),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              photo['uploadedBy'],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.favorite,
                                size: 16,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${photo['likes']}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
