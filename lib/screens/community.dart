import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../services/auth.dart';
import '../widgets/common.dart';
import 'profile.dart';

const topicsList = ['irrigation', 'diseases', 'pests', 'soil', 'harvest', 'general'];
String topicName(BuildContext c, String t) => switch (t) {
  'irrigation' => c.tr('الري', 'Irrigation'), 'diseases' => c.tr('الأمراض', 'Diseases'), 'pests' => c.tr('الآفات', 'Pests'),
  'soil' => c.tr('التربة', 'Soil'), 'harvest' => c.tr('الحصاد', 'Harvest'), _ => c.tr('عام', 'General') };

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});
  @override
  State<CommunityScreen> createState() => _CmState();
}

class _CmState extends State<CommunityScreen> {
  String _topic = 'all';
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    if (!AuthService.available) {
      return Scaffold(appBar: AppBar(title: Text(context.tr('المجتمع', 'Community'))), body: Empty(Icons.cloud_off, context.tr('المجتمع غير متاح', 'Community unavailable'), context.tr('هذه النسخة غير متصلة بخدمة المجتمع. باقي التطبيق يعمل بدون إنترنت.', 'This build is not connected to the community service. The rest of the app works offline.')));
    }
    final user = AuthService.user;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('المجتمع', 'Community'))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Banner2(context.tr('المنشورات من مستخدمين عاديين وآراء غير موثقة، وليست نصيحة مهنية. الوسم "مرشد" يعني فقط أن المستخدم أعلن ذلك بنفسه ولم يتحقق منه التطبيق. لا تتبع جرعات مبيدات من أحد هنا.', 'Posts are unverified opinions from regular users, not professional advice. A "claims adviser" tag only means the user said so; the app did not verify it. Do not follow pesticide doses from anyone here.'), color: AppColors.info)),
        SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: ChoiceChip(label: Text(context.tr('الكل', 'All')), selected: _topic == 'all', onSelected: (_) => setState(() => _topic = 'all'))),
          Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: ChoiceChip(label: Text(context.tr('أتابعها', 'Followed')), selected: _topic == 'followed', onSelected: (_) => setState(() => _topic = 'followed'))),
          for (final t in topicsList) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: GestureDetector(
            onLongPress: () { s.topics.contains(t) ? s.topics.remove(t) : s.topics.add(t); s.saveLists(); snack(context, s.topics.contains(t) ? context.tr('تتابع هذا الموضوع', 'Following topic') : context.tr('أُلغيت المتابعة', 'Unfollowed')); },
            child: ChoiceChip(avatar: s.topics.contains(t) ? const Icon(Icons.star, size: 14) : null, label: Text(topicName(context, t)), selected: _topic == t, onSelected: (_) => setState(() => _topic = t)))),
        ])),
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('posts').orderBy('created', descending: true).limit(50).snapshots(),
          builder: (c, snap) {
            if (snap.hasError) return Empty(Icons.error_outline, c.tr('تعذر التحميل', 'Could not load'), c.tr('تحقق من الإنترنت أو سجل الدخول', 'Check your internet or sign in'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            var docs = snap.data!.docs.where((d) => d.data()['hidden'] != true).toList();
            if (_topic == 'followed') docs = docs.where((d) => s.topics.contains(d.data()['topic'])).toList();
            else if (_topic != 'all') docs = docs.where((d) => d.data()['topic'] == _topic).toList();
            if (docs.isEmpty) return Empty(Icons.forum_outlined, c.tr('لا منشورات', 'No posts'), c.tr('كن أول من ينشر', 'Be the first to post'));
            return ListView(padding: Pad.page, children: [for (final d in docs) PostCard(doc: d)]);
          })),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (user == null) { Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())); return; }
          if (!user.emailVerified) { snack(context, context.tr('فعّل بريدك أولا من الملف الشخصي', 'Verify your email first in Profile')); return; }
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewPost()));
        },
        icon: const Icon(Icons.edit), label: Text(context.tr('منشور', 'Post'))),
    );
  }
}

class PostCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  const PostCard({super.key, required this.doc});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final d = doc.data();
    final user = AuthService.user;
    final liked = s.likedPosts.contains(doc.id);
    Uint8List? thumb;
    try { if ((d['thumb'] ?? '') != '') thumb = base64Decode(d['thumb']); } catch (_) {}
    return Card(margin: const EdgeInsets.only(bottom: 12), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 18)),
        const SizedBox(width: 8),
        Expanded(child: Text('${d['name'] ?? '?'}', style: const TextStyle(fontWeight: FontWeight.w700))),
        if (d['role'] == 'adviser') Pill(context.tr('يدّعي أنه مرشد (غير موثق)', 'Claims adviser (unverified)'), AppColors.warn),
        Pill(topicName(context, '${d['topic']}'), AppColors.green),
      ]),
      const SizedBox(height: 8),
      Text('${d['text'] ?? ''}'),
      if (thumb != null) Padding(padding: const EdgeInsets.only(top: 8), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(thumb, height: 160, fit: BoxFit.cover))),
      Row(children: [
        IconButton(icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? AppColors.danger : null), onPressed: () async {
          if (liked) return;
          s.likedPosts.add(doc.id); await s.saveLists();
          await doc.reference.update({'likes': FieldValue.increment(1)});
        }),
        Text('${d['likes'] ?? 0}'),
        IconButton(icon: const Icon(Icons.comment_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PostScreen(ref: doc.reference)))),
        IconButton(icon: Icon(s.savedPosts.contains(doc.id) ? Icons.bookmark : Icons.bookmark_border), onPressed: () { s.savedPosts.contains(doc.id) ? s.savedPosts.remove(doc.id) : s.savedPosts.add(doc.id); s.saveLists(); }),
        const Spacer(),
        IconButton(icon: const Icon(Icons.flag_outlined), tooltip: context.tr('إبلاغ عن معلومة مضللة', 'Report misinformation'), onPressed: () async {
          if (user == null) { snack(context, context.tr('سجل الدخول للإبلاغ', 'Sign in to report')); return; }
          await doc.reference.collection('reports').doc(user.uid).set({'by': user.uid, 'at': FieldValue.serverTimestamp()});
          if (context.mounted) snack(context, context.tr('تم الإبلاغ. يُخفى المنشور بعد عدة بلاغات.', 'Reported. Posts are hidden after several reports.'));
        }),
      ]),
    ])));
  }
}

class PostScreen extends StatefulWidget {
  final DocumentReference<Map<String, dynamic>> ref;
  const PostScreen({super.key, required this.ref});
  @override
  State<PostScreen> createState() => _PsState();
}

class _PsState extends State<PostScreen> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final user = AuthService.user;
    return Scaffold(appBar: AppBar(title: Text(context.tr('التعليقات', 'Comments'))), body: Column(children: [
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: widget.ref.collection('comments').orderBy('created').snapshots(),
        builder: (c, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final ds = snap.data!.docs;
          if (ds.isEmpty) return Empty(Icons.comment_outlined, c.tr('لا تعليقات', 'No comments'), '');
          return ListView(children: [for (final d in ds) ListTile(title: Text('${d.data()['text']}'), subtitle: Text('${d.data()['name'] ?? ''}'))]);
        })),
      SafeArea(child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [
        Expanded(child: TextField(controller: _c, decoration: InputDecoration(hintText: context.tr('اكتب تعليقا...', 'Write a comment...')))),
        IconButton.filled(icon: const Icon(Icons.send), onPressed: () async {
          if (user == null || !user.emailVerified) { snack(context, context.tr('سجل الدخول وفعّل بريدك', 'Sign in and verify your email')); return; }
          final t = _c.text.trim();
          if (t.isEmpty || t.length > 500) return;
          await widget.ref.collection('comments').add({'uid': user.uid, 'name': user.displayName ?? 'User', 'text': t, 'created': FieldValue.serverTimestamp()});
          _c.clear();
        }),
      ]))),
    ]));
  }
}

class NewPost extends StatefulWidget {
  const NewPost({super.key});
  @override
  State<NewPost> createState() => _NpState();
}

class _NpState extends State<NewPost> {
  final _t = TextEditingController();
  String _topic = 'general';
  String _thumb = '';
  bool _busy = false;

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (x == null) return;
    final im = img.decodeImage(await x.readAsBytes());
    if (im == null) return;
    final small = img.copyResize(im, width: 360);
    setState(() => _thumb = base64Encode(img.encodeJpg(small, quality: 60)));
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.read(context);
    return Scaffold(appBar: AppBar(title: Text(context.tr('منشور جديد', 'New post'))), body: ListView(padding: Pad.page, children: [
      DropdownButtonFormField<String>(initialValue: _topic, items: [for (final t in topicsList) DropdownMenuItem(value: t, child: Text(topicName(context, t)))], onChanged: (v) => setState(() => _topic = v!)),
      const SizedBox(height: 10),
      TextField(controller: _t, maxLines: 6, maxLength: 800, decoration: InputDecoration(hintText: context.tr('اكتب سؤالك أو تجربتك. لا تذكر جرعات مبيدات.', 'Write your question or experience. Do not share pesticide doses.'))),
      if (_thumb.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Image.memory(base64Decode(_thumb), height: 140)),
      OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.image), label: Text(context.tr('أضف صورة صغيرة', 'Add a small image'))),
      const SizedBox(height: 12),
      FilledButton(onPressed: _busy ? null : () async {
        final u = AuthService.user!;
        final text = _t.text.trim();
        if (text.length < 5) return;
        setState(() => _busy = true);
        try {
          await FirebaseFirestore.instance.collection('posts').add({'uid': u.uid, 'name': u.displayName ?? 'User', 'role': s.settings.role == 'researcher' ? 'adviser' : 'user', 'topic': _topic, 'text': text, 'thumb': _thumb, 'likes': 0, 'hidden': false, 'created': FieldValue.serverTimestamp()});
          if (mounted) Navigator.pop(context);
        } catch (_) {
          if (mounted) { snack(context, context.tr('تعذر النشر', 'Could not post')); setState(() => _busy = false); }
        }
      }, child: Text(context.tr('نشر', 'Publish'))),
    ]));
  }
}
