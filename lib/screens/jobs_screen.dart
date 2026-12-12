import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jobs & volunteering')),
      body: StreamListView<Job>(
        stream: context.repo.jobs(),
        emptyMessage: 'There are no open positions right now.',
        itemBuilder: (context, j) => Card(
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            leading: const IconBadge(icon: Icons.work_rounded, size: 46),
            title: Text(
              j.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              [
                j.department,
                j.location,
                j.type,
              ].where((s) => s.isNotEmpty).join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => JobDetailScreen(job: j))),
          ),
        ),
      ),
    );
  }
}

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key, required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(job.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            [
              job.department,
              job.location,
              job.type,
            ].where((s) => s.isNotEmpty).join(' · '),
            style: t.labelLarge,
          ),
          if (job.deadline != null)
            Text(
              'Apply by ${dateFormat.format(job.deadline!)}',
              style: t.labelLarge,
            ),
          const SizedBox(height: 16),
          Text(job.description, style: t.bodyLarge),
          if (job.requirements.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Requirements', style: t.titleMedium),
            for (final r in job.requirements)
              ListTile(
                dense: true,
                leading: const Icon(Icons.check, size: 18),
                title: Text(r),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => JobApplicationScreen(job: job)),
            ),
            child: const Text('Apply now'),
          ),
        ),
      ),
    );
  }
}

class JobApplicationScreen extends StatefulWidget {
  const JobApplicationScreen({super.key, required this.job});
  final Job job;

  @override
  State<JobApplicationScreen> createState() => _JobApplicationScreenState();
}

class _JobApplicationScreenState extends State<JobApplicationScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _cover = TextEditingController();
  final _cv = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.repo.submitApplication(
        JobApplication(
          jobId: widget.job.id,
          jobTitle: widget.job.title,
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          coverLetter: _cover.text.trim(),
          cvLink: _cv.text.trim(),
        ),
      );
      if (!mounted) return;
      showSnack(context, 'Application sent. We will contact you.');
      Navigator.of(context)
        ..pop()
        ..pop();
    } catch (e) {
      if (mounted) showSnack(context, 'Could not send: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _cover, _cv]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _dec(String label) => InputDecoration(labelText: label);
  String? _required(String? v) => (v ?? '').trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Apply: ${widget.job.title}')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: _dec('Full name'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: _dec('Email'),
              validator: (v) =>
                  (v ?? '').contains('@') ? null : 'Enter a valid email',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _dec('Phone'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cv,
              keyboardType: TextInputType.url,
              decoration: _dec(
                'Link to CV (Google Drive, Dropbox…) – optional',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cover,
              maxLines: 6,
              decoration: _dec('Why are you a good fit?'),
              validator: _required,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit application'),
            ),
          ],
        ),
      ),
    );
  }
}
