import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../cubits/profile/profile_cubit.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _birthDateController;
  DateTime? _birthDate;
  String? _gender;

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthBloc>().state.user!;

    _name = TextEditingController(
      text: user.name,
    );

    _birthDate = user.birthDate;
    _birthDateController = TextEditingController(
      text: _birthDate == null ? '' : _dateLabel(_birthDate!),
    );

    _gender = (user.gender == 'L' || user.gender == 'P')
        ? user.gender
        : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final first = DateTime(1900);
    var last = DateTime(now.year - 1, now.month, now.day);
    // Tangani 29 Februari saat tahun sebelumnya bukan tahun kabisat.
    if (AppUser.calculateAge(last, now) < 1) {
      last = DateTime(last.year, last.month, last.day - 1);
    }
    final requested = _birthDate ?? DateTime(now.year - 18, now.month, now.day);
    final initial = requested.isBefore(first)
        ? first
        : (requested.isAfter(last) ? last : requested);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      initialDatePickerMode: DatePickerMode.year,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (!mounted || picked == null) return;
    setState(() {
      _birthDate = DateTime(picked.year, picked.month, picked.day);
      _birthDateController.text = _dateLabel(_birthDate!);
    });
  }

  void _save() {
    if (_gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis kelamin terlebih dahulu.')),
      );
      return;
    }
    final current = context.read<AuthBloc>().state.user!;

    context.read<ProfileCubit>().updateProfile(
      current: current,
      name: _name.text,
      birthDate: _birthDate,
      gender: _gender!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message ?? 'Gagal menyimpan profil.',
              ),
            ),
          );
        }

        if (state.status == ProfileStatus.updated &&
            state.user != null) {
          context.read<AuthBloc>().add(
            AuthUserUpdated(state.user!),
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message ?? 'Profil diperbarui.',
              ),
            ),
          );

          context.pop(true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profil'),
        ),
        body: PageWidth(
          maxWidth: 600,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                ),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: _birthDateController,
                readOnly: true,
                onTap: _pickBirthDate,
                decoration: InputDecoration(
                  labelText: 'Tanggal Lahir',
                  hintText: 'DD/MM/YYYY',
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  helperText: _birthDate == null
                      ? 'Pilih tanggal lahir untuk menghitung umur otomatis.'
                      : 'Umur saat ini: ${AppUser.calculateAge(_birthDate!, DateTime.now())} tahun',
                  helperMaxLines: 2,
                ),
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'L',
                    child: Text('Laki-laki'),
                  ),
                  DropdownMenuItem(
                    value: 'P',
                    child: Text('Perempuan'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _gender = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  final isLoading =
                      state.status == ProfileStatus.loading;

                  return FilledButton(
                    onPressed: isLoading ? null : _save,
                    child: Text(
                      isLoading
                          ? 'Menyimpan...'
                          : 'Simpan',
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}