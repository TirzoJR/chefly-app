import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/widgets/star_rating.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RatingsAndComments extends StatefulWidget {
  final String recipeId;
  const RatingsAndComments({super.key, required this.recipeId});

  @override
  State<RatingsAndComments> createState() => _RatingsAndCommentsState();
}

class _RatingsAndCommentsState extends State<RatingsAndComments> {
  final _commentController = TextEditingController();
  final _firestoreService = FirestoreService();
  double _userRating = 0;

  void _submitComment() {
    if (_commentController.text.trim().isNotEmpty && _userRating > 0) {
      // Primero actualizamos el promedio general de la receta
      _firestoreService.updateRating(widget.recipeId, _userRating);
      // Luego, añadimos el comentario con su calificación individual
      _firestoreService.addComment(widget.recipeId, _commentController.text.trim(), _userRating);

      _commentController.clear();
      setState(() => _userRating = 0);
      FocusScope.of(context).unfocus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una calificación y escribe un comentario.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Califica esta receta:', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        StarRating(
          rating: _userRating,
          onRatingChanged: (rating) => setState(() => _userRating = rating),
          color: Colors.amber,
          size: 32,
        ),
        const Divider(height: 32),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('recipes').doc(widget.recipeId).collection('comments')
              .orderBy('createdAt', descending: true).snapshots(),
          builder: (context, snapshot) {
            final commentCount = snapshot.data?.docs.length ?? 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comentarios ($commentCount)', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: 'Escribe un comentario...',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _submitComment,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (!snapshot.hasData) const Center(child: CircularProgressIndicator()),
                if (snapshot.hasData && snapshot.data!.docs.isEmpty)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No hay comentarios aún. ¡Sé el primero en comentar!'),
                  )),
                if (snapshot.hasData)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var comment = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      final Timestamp? timestamp = comment['createdAt'];
                      final String date = timestamp != null
                          ? DateFormat('dd MMM yyyy', 'es_MX').format(timestamp.toDate())
                          : '';
                      return ListTile(
                        title: Row(
                          children: [
                            Text(comment['authorName'] ?? 'Anónimo', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            StarRating(rating: (comment['rating'] ?? 0.0).toDouble(), color: Colors.amber, size: 16),
                          ],
                        ),
                        subtitle: Text(comment['text'] ?? ''),
                        trailing: Text(date, style: Theme.of(context).textTheme.bodySmall),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}