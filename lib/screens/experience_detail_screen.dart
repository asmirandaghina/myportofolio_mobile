import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar hanya tampil kalau thumbnail tidak kosong.
            if (experience.thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  experience.thumbnail,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 220,
                      child: Center(child: Icon(Icons.broken_image, size: 48)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text('Kategori', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(experience.categoryDisplay),
            if (experience.periodLabel.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Periode', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(experience.periodLabel),
            ],
            const SizedBox(height: 16),
            Text('Deskripsi', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(experience.description),
            const SizedBox(height: 16),
            Text('Bintang', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('${experience.starCount}'),
            if (experience.starredByNames.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Diberi bintang oleh', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(experience.starredByNames),
            ],
          ],
        ),
      ),
    );
  }
}
