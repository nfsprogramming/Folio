import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import '../theme/theme_provider.dart';
import '../widgets/smooth.dart';

/// The reader's name and picture, kept only on this phone.
class Profile {
  final String name;

  /// '' for initials, 'icon:N' for a drawn one, 'photo:path' for a picture.
  final String avatar;
  const Profile(this.name, this.avatar);

  String get shownName => name.isEmpty ? 'Reader' : name;

  String get initials {
    final words = shownName.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
  }
}

class ProfileNotifier extends Notifier<Profile> {
  @override
  Profile build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    var name = prefs.getString('user_name') ?? '';
    if (name == 'Guest Reader') name = '';
    return Profile(name, prefs.getString('user_avatar') ?? '');
  }

  Future<void> setName(String name) async {
    state = Profile(name.trim(), state.avatar);
    await ref.read(sharedPreferencesProvider).setString('user_name', state.name);
  }

  Future<void> setAvatar(String avatar) async {
    state = Profile(state.name, avatar);
    await ref.read(sharedPreferencesProvider).setString('user_avatar', avatar);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, Profile>(ProfileNotifier.new);

const _icons = [
  Icons.auto_stories_rounded,
  Icons.local_cafe_rounded,
  Icons.pets_rounded,
  Icons.nightlight_round,
  Icons.eco_rounded,
  Icons.rocket_launch_rounded,
  Icons.music_note_rounded,
  Icons.brush_rounded,
];
const _colors = [
  Color(0xFF2F3E5C),
  Color(0xFFB65A3C),
  Color(0xFF4F6B4E),
  Color(0xFF6B4E71),
  Color(0xFF2E6F73),
  Color(0xFF9A6A2F),
];

class ProfileAvatar extends StatelessWidget {
  final Profile profile;
  final double size;
  const ProfileAvatar(this.profile, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final seed = profile.shownName.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
    var color = _colors[seed % _colors.length];
    final icon = profile.avatar.startsWith('icon:') ? int.tryParse(profile.avatar.substring(5)) : null;
    if (icon != null) color = _colors[icon % _colors.length];
    final photo = profile.avatar.startsWith('photo:') ? File(profile.avatar.substring(6)) : null;

    final drawn = Center(
      child: icon != null
          ? Icon(_icons[icon % _icons.length], color: Colors.white, size: size * 0.52)
          : Text(profile.initials,
              style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.36)),
    );
    return AnimatedContainer(
      duration: FolioUi.medium,
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: photo != null
          ? Image.file(photo, fit: BoxFit.cover, cacheWidth: 300, errorBuilder: (_, _, _) => drawn)
          : drawn,
    );
  }
}

Future<String?> _pickPhoto() async {
  final picked = await FilePicker.pickFiles(type: FileType.image);
  final path = picked.firstOrNull?.path;
  if (path == null) return null;
  final dir = await getApplicationDocumentsDirectory();
  // A new name each time, so the old picture is never shown from memory.
  final copy = await File(path).copy('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}');
  return 'photo:${copy.path}';
}

Future<void> showAvatarPicker(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: FolioUi.panel(context),
      builder: (context) => Consumer(builder: (context, ref, _) {
        final profile = ref.watch(profileProvider);
        final notifier = ref.read(profileProvider.notifier);
        Widget choice(String avatar) {
          final on = profile.avatar == avatar;
          return Pressable(
            child: GestureDetector(
              onTap: () => notifier.setAvatar(avatar),
              child: AnimatedContainer(
                duration: FolioUi.medium,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? FolioTheme.coral : Colors.transparent, width: 2.5),
                ),
                child: ProfileAvatar(Profile(profile.name, avatar), size: 56),
              ),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(FolioUi.margin),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Choose your avatar', style: FolioUi.heading(context)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [choice(''), for (var i = 0; i < _icons.length; i++) choice('icon:$i')],
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: FolioTheme.coral),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Use a photo from this phone'),
                onPressed: () async {
                  final photo = await _pickPhoto();
                  if (photo != null) await notifier.setAvatar(photo);
                },
              ),
            ]),
          ),
        );
      }),
    );
