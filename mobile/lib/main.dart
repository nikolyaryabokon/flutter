import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/students_controller.dart';
import 'screens/future_demo_page.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const details = '/details';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;
  if (databaseUrl.isNotEmpty) {
    try {
      await Firebase.initializeApp(options: kIsWeb ? webFirebaseOptions : null);
    } catch (error) {
      initError = error.toString();
    }
  }
  runApp(StudentsApp(initError: initError));
}

class StudentsApp extends StatelessWidget {
  const StudentsApp({super.key, this.initError});

  final String? initError;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Студенты · Firebase',
      debugShowCheckedModeBanner: false,
      initialBinding: BindingsBuilder(() {
        Get.put(StudentsController(initError: initError));
      }),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2841AF),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF0F3FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F7FE),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const StudentsPage(),
        AppRoutes.details: (_) => const FutureDemoPage(),
      },
    );
  }
}

class StudentsPage extends GetView<StudentsController> {
  const StudentsPage({super.key});

  static const _canvas = Color(0xFFF0F3FC);
  static const _navy = Color(0xFF142556);
  static const _muted = Color(0xFF4A5875);
  static const _line = Color(0xFFDCE3F4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 900;
            final sidebar = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _connectionPanel(context),
                const SizedBox(height: 16),
                _modesPanel(context),
              ],
            );
            final journal = _journal(context);

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1192),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 36 : 18,
                    18,
                    wide ? 36 : 18,
                    40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _masthead(context),
                      const SizedBox(height: 20),
                      _cover(context, wide: wide),
                      const SizedBox(height: 24),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 290, child: sidebar),
                            const SizedBox(width: 22),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  journal,
                                  const SizedBox(height: 16),
                                  _tools(context),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        sidebar,
                        const SizedBox(height: 16),
                        journal,
                        const SizedBox(height: 20),
                        _tools(context),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _masthead(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            'Студенты',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: _navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Semantics(
          label: controller.configured
              ? 'Firebase подключён'
              : 'Firebase недоступен',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  controller.configured
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  color: _navy,
                  size: 17,
                ),
                const SizedBox(width: 6),
                const Text('Firebase', style: TextStyle(color: _navy)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _cover(BuildContext context, {required bool wide}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _JournalCover(wide: wide)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 40 : 22,
              vertical: wide ? 36 : 26,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Журнал студентов',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontSize: wide ? 53 : 34,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: wide ? -2.0 : -0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Храните записи о студентах и сравнивайте ручное обновление списка с синхронизацией в реальном времени.',
                    style: TextStyle(
                      color: Color(0xFFE1E8FF),
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child, Color color = Colors.white}) {
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _line),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }

  Text _heading(BuildContext context, String label) => Text(
    label,
    style: Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(color: _navy, fontWeight: FontWeight.w800),
  );

  Widget _connectionPanel(BuildContext context) {
    return _panel(
      child: Obx(() {
        final account = controller.account.value;
        final busy = controller.busy.value;
        final message = controller.message.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, 'Доступ к журналу'),
            const SizedBox(height: 10),
            if (!controller.configured)
              const Text(
                'Настройте подключение к Firebase по инструкции в README.',
              )
            else if (account == null) ...[
              const Text(
                'Выберите способ входа.',
                style: TextStyle(color: _muted),
              ),
              const SizedBox(height: 12),
              for (final entry in StudentsController.providers.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () =>
                              controller.run(() => controller.login(entry.key)),
                    icon: Icon(switch (entry.key) {
                      'github' => Icons.code_rounded,
                      'google' => Icons.alternate_email_rounded,
                      _ => Icons.person_outline_rounded,
                    }, size: 18),
                    label: Text(entry.value),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
            ] else ...[
              Text(
                account,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (kIsWeb &&
                  !controller.githubLinked.value &&
                  !controller.isAnonymousUser.value)
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => controller.run(controller.linkGithub),
                  child: const Text('Привязать GitHub'),
                ),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () => controller.run(() => controller.auth.signOut()),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Выйти'),
              ),
            ],
            if (busy) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _modesPanel(BuildContext context) {
    return _panel(
      child: Obx(() {
        final selectedMode = controller.mode.value;
        final busy = controller.busy.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, 'Синхронизация'),
            const SizedBox(height: 12),
            for (
              var index = 0;
              index < StudentsController.modes.length;
              index++
            )
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Semantics(
                  selected: selectedMode == index,
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    selected: selectedMode == index,
                    selectedTileColor: const Color(0xFFE3EAFF),
                    leading: Icon(
                      index == 0 ? Icons.refresh_rounded : Icons.bolt_rounded,
                      size: 19,
                    ),
                    title: Text(StudentsController.modes[index]),
                    onTap: busy || selectedMode == index
                        ? null
                        : () => controller.changeMode(index),
                  ),
                ),
              ),
            const SizedBox(height: 5),
            Text(
              StudentsController.modeDescriptions[selectedMode],
              style: const TextStyle(color: _muted),
            ),
          ],
        );
      }),
    );
  }

  Widget _journal(BuildContext context) {
    return Obx(() {
      final signedIn = controller.account.value != null;
      final students = controller.rows.toList();
      final busy = controller.busy.value;
      final status = controller.dataStatus.value;
      final http = controller.httpStatus.value;
      return _panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, 'Список студентов'),
            const SizedBox(height: 12),
            const Divider(height: 1, color: _line),
            if (!signedIn || students.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 8,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE6ECFF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.groups_outlined,
                        color: Color(0xFF2841AF),
                        size: 29,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      signedIn
                          ? 'Список пока пуст'
                          : 'Войдите, чтобы открыть журнал',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      signedIn
                          ? 'Добавьте студента в форме ниже.'
                          : 'Список доступен после входа, в том числе гостевого.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
            if (signedIn) ...[
              for (final row in students)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE6ECFF),
                    foregroundColor: _navy,
                    child: Icon(Icons.person_outline_rounded),
                  ),
                  title: Text('${row['name'] ?? ''}'),
                  subtitle: Text('${row['major'] ?? ''}'),
                  trailing: Text(
                    '${row['gradYear'] ?? ''}',
                    style: const TextStyle(color: _muted),
                  ),
                ),
              const Divider(height: 1, color: _line),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => controller.run(controller.refreshViaHttp),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Обновить список (HTTP GET)'),
                  ),
                  if (http != null)
                    Text(http, style: const TextStyle(color: _muted)),
                  if (status != null && status != 'Список пока пуст.')
                    Text(status, style: const TextStyle(color: _muted)),
                ],
              ),
              const SizedBox(height: 20),
              _studentForm(context, busy: busy),
            ],
          ],
        ),
      );
    });
  }

  Widget _studentForm(BuildContext context, {required bool busy}) {
    return Form(
      key: controller.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Новая запись',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: controller.nameController,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Имя'),
            validator: controller.requiredText,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.majorController,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Специальность'),
            validator: controller.requiredText,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.yearController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Год выпуска'),
            validator: (text) {
              final year = int.tryParse(text?.trim() ?? '');
              return year == null || year < 1900 || year > 2200
                  ? 'От 1900 до 2200'
                  : null;
            },
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: busy ? null : () => controller.run(controller.insert),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Добавить студента'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tools(BuildContext context) {
    return _panel(
      color: const Color(0xFFE8EDFC),
      child: Obx(() {
        final status = controller.notificationStatus.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(context, 'Практикум'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: controller.sendTestNotification,
                  icon: const Icon(Icons.notifications_none_rounded, size: 18),
                  label: const Text('Отправить пуш-уведомление'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.details),
                  icon: const Icon(Icons.timer_outlined, size: 18),
                  label: const Text('Экран FutureBuilder (pushNamed)'),
                ),
              ],
            ),
            if (status != null) ...[
              const SizedBox(height: 10),
              Text(status, style: const TextStyle(color: _muted)),
            ],
          ],
        );
      }),
    );
  }
}

class _JournalCover extends CustomPainter {
  const _JournalCover({required this.wide});

  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFF243EAA), BlendMode.src);
    final ink = Paint()..color = const Color(0xFF3B55BD);
    final accent = Paint()..color = const Color(0xFFFFC477);
    if (!wide) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 4, size.width * 0.26, 4),
        accent,
      );
      return;
    }

    canvas.save();
    canvas.translate(size.width - 210, size.height * 0.53);
    canvas.rotate(-0.15);
    for (var row = 0; row < 3; row++) {
      final top = -67.0 + row * 50;
      final strip = Rect.fromLTWH(-112, top, 225, 38);
      canvas.drawRRect(
        RRect.fromRectAndRadius(strip, const Radius.circular(9)),
        ink,
      );
      canvas.drawCircle(
        Offset(-87, top + 19),
        10,
        row == 1 ? accent : (Paint()..color = const Color(0xFFA8B8FF)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-66, top + 16, 106 - row * 16, 6),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF99ACF9),
      );
      canvas.drawCircle(Offset(87, top + 19), 4, accent);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_JournalCover oldDelegate) => oldDelegate.wide != wide;
}
