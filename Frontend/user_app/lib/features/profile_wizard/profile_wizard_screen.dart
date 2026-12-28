import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/data/master_data.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/searchable_option_picker.dart';

/// Screens 06–10: 5-Step Guided Profile Creation Wizard
/// (Step 06 Basic, Step 07 Dynamic Religion/Cultural, Step 08 Education & Career,
///  Step 09 Family & About You, Step 10 Photo & Partner Preferences).
class ProfileWizardScreen extends ConsumerStatefulWidget {
  const ProfileWizardScreen({super.key, this.initialStep = 0});

  final int initialStep;

  @override
  ConsumerState<ProfileWizardScreen> createState() => _ProfileWizardScreenState();
}

class _ProfileWizardScreenState extends ConsumerState<ProfileWizardScreen> {
  late int _step;
  final _nameCtrl = TextEditingController();
  final _subCasteCtrl = TextEditingController();
  final _gotraCtrl = TextEditingController();
  final _jamatCtrl = TextEditingController();
  final _dioceseCtrl = TextEditingController();
  final _occupationCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _motherCtrl = TextEditingController();
  final _nativeCtrl = TextEditingController();
  final _aboutMeCtrl = TextEditingController();
  final _aboutFamilyCtrl = TextEditingController();
  final _photoUrlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 4);
    final d = ref.read(profileDraftProvider);
    _nameCtrl.text = d.fullName;
    _subCasteCtrl.text = d.subCaste;
    _gotraCtrl.text = d.gotra;
    _jamatCtrl.text = d.jamatDivision;
    _dioceseCtrl.text = d.dioceseParish;
    _occupationCtrl.text = d.occupation;
    _fatherCtrl.text = d.fathersOccupation;
    _motherCtrl.text = d.mothersOccupation;
    _nativeCtrl.text = d.nativePlace;
    _aboutMeCtrl.text = d.aboutMe;
    _aboutFamilyCtrl.text = d.aboutFamily;
    _photoUrlCtrl.text = d.photoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subCasteCtrl.dispose();
    _gotraCtrl.dispose();
    _jamatCtrl.dispose();
    _dioceseCtrl.dispose();
    _occupationCtrl.dispose();
    _fatherCtrl.dispose();
    _motherCtrl.dispose();
    _nativeCtrl.dispose();
    _aboutMeCtrl.dispose();
    _aboutFamilyCtrl.dispose();
    _photoUrlCtrl.dispose();
    super.dispose();
  }

  void _syncControllers() {
    ref.read(profileDraftProvider.notifier).update(
          (d) => d.copyWith(
            fullName: _nameCtrl.text.trim(),
            subCaste: _subCasteCtrl.text.trim(),
            gotra: _gotraCtrl.text.trim(),
            jamatDivision: _jamatCtrl.text.trim(),
            dioceseParish: _dioceseCtrl.text.trim(),
            occupation: _occupationCtrl.text.trim(),
            fathersOccupation: _fatherCtrl.text.trim(),
            mothersOccupation: _motherCtrl.text.trim(),
            nativePlace: _nativeCtrl.text.trim(),
            aboutMe: _aboutMeCtrl.text.trim(),
            aboutFamily: _aboutFamilyCtrl.text.trim(),
            photoUrl: _photoUrlCtrl.text.trim(),
          ),
        );
  }

  int _ageFromDob(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  Future<void> _pickDob(ProfileDraft draft) async {
    final minAge = draft.gender == 'Female' ? 18 : 21;
    final latestAllowed = DateTime(DateTime.now().year - minAge, DateTime.now().month, DateTime.now().day);
    final picked = await showDatePicker(
      context: context,
      initialDate: draft.dateOfBirth ?? DateTime(1998, 5, 12),
      firstDate: DateTime(1960),
      lastDate: latestAllowed,
    );
    if (picked != null) {
      final age = _ageFromDob(picked);
      if (age < minAge) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Minimum legal age is $minAge years.')),
        );
        return;
      }
      ref.read(profileDraftProvider.notifier).update((d) => d.copyWith(dateOfBirth: picked));
    }
  }

  Future<void> _persistDraftToBackend() async {
    final d = ref.read(profileDraftProvider);
    final dob = d.dateOfBirth ?? DateTime(1996, 5, 12);
    final dobStr =
        '${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}';
    try {
      await ref.read(apiClientProvider).updateMyProfile({
        'fullName': d.fullName.isEmpty ? 'Member' : d.fullName,
        'profileCreatedBy': d.createdFor.toUpperCase(),
        'gender': d.gender.toUpperCase(),
        'dateOfBirth': dobStr,
        'heightCm': d.heightCm,
        'maritalStatus': d.maritalStatus.toUpperCase().replaceAll(' ', '_'),
        'religion': d.religion.toUpperCase(),
        'community': d.caste,
        'subCommunity': d.subCaste,
        'motherTongue': ref.read(localeProvider).languageCode,
        'religionDetails': {
          if (d.rasi.isNotEmpty) 'rasi': d.rasi,
          if (d.nakshatra.isNotEmpty) 'nakshatra': d.nakshatra,
          if (d.gotra.isNotEmpty) 'gothram': d.gotra,
          if (d.dosham.isNotEmpty) 'dosham': d.dosham,
          if (d.sect.isNotEmpty) 'sect': d.sect,
          if (d.denomination.isNotEmpty) 'denomination': d.denomination,
        },
        'education': d.qualification,
        'occupation': d.occupation,
        'city': d.workCity,
        'country': d.workCountry,
        'diet': d.diet.toUpperCase().replaceAll(' ', '_'),
        'bio': d.aboutMe,
      });
    } catch (_) {
      // Non-blocking in offline/widget-test mode.
    }
  }

  Future<void> _next() async {
    _syncControllers();
    if (_step < 4) {
      setState(() => _step++);
    } else {
      await _persistDraftToBackend();
      ref.read(authProvider.notifier).completeProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile completed successfully!')),
      );
      context.go('/home');
    }
  }

  Future<void> _saveAndExit() async {
    _syncControllers();
    await _persistDraftToBackend();
    ref.read(authProvider.notifier).completeProfile();
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = ref.watch(profileDraftProvider);

    final titles = [
      l10n.stepBasicDetails,
      l10n.stepReligionCulture,
      l10n.stepEducationCareer,
      l10n.stepFamilyAbout,
      l10n.stepPhotoPreferences,
    ];

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        title: Text(titles[_step]),
        actions: [
          TextButton(
            onPressed: _saveAndExit,
            child: Text(l10n.saveAndContinueLater),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.stepOf(_step + 1, 5),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: InaiColors.primary,
                              ),
                        ),
                        Text(
                          '${draft.completionPercent}% complete',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_step + 1) / 5,
                        minHeight: 8,
                        backgroundColor: InaiColors.primaryLight,
                        valueColor: const AlwaysStoppedAnimation(InaiColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: _buildStepBody(context, draft, l10n),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                decoration: const BoxDecoration(
                  color: InaiColors.surface,
                  border: Border(top: BorderSide(color: InaiColors.border)),
                ),
                child: Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _syncControllers();
                            setState(() => _step--);
                          },
                          child: Text(l10n.backStep),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(_step == 4 ? l10n.finishProfile : l10n.nextStep),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody(BuildContext context, ProfileDraft draft, AppLocalizations l10n) {
    switch (_step) {
      case 0:
        return _stepBasic(context, draft, l10n);
      case 1:
        return ReligionCulturalStepForm(
          draft: draft,
          subCasteCtrl: _subCasteCtrl,
          gotraCtrl: _gotraCtrl,
          jamatCtrl: _jamatCtrl,
          dioceseCtrl: _dioceseCtrl,
          onUpdate: (fn) => ref.read(profileDraftProvider.notifier).update(fn),
        );
      case 2:
        return _stepEducationCareer(context, draft, l10n);
      case 3:
        return _stepFamilyAbout(context, draft, l10n);
      default:
        return _stepPhotoPreferences(context, draft, l10n);
    }
  }

  Widget _stepBasic(BuildContext context, ProfileDraft draft, AppLocalizations l10n) {
    final dobText = draft.dateOfBirth == null
        ? 'Select Date of Birth'
        : '${draft.dateOfBirth!.day.toString().padLeft(2, '0')}-${draft.dateOfBirth!.month.toString().padLeft(2, '0')}-${draft.dateOfBirth!.year} (${_ageFromDob(draft.dateOfBirth!)} yrs)';

    return SectionCard(
      title: l10n.stepBasicDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.profileCreatedFor, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MasterData.createdForOptions
                .map(
                  (opt) => ChoiceChip(
                    label: Text(opt),
                    selected: draft.createdFor == opt,
                    onSelected: (_) => ref
                        .read(profileDraftProvider.notifier)
                        .update((d) => d.copyWith(createdFor: opt)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(labelText: l10n.fullName),
          ),
          const SizedBox(height: 16),
          Text(l10n.gender, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _GenderCard(
                  label: l10n.male,
                  icon: Icons.male_rounded,
                  selected: draft.gender == 'Male',
                  onTap: () => ref
                      .read(profileDraftProvider.notifier)
                      .update((d) => d.copyWith(gender: 'Male')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GenderCard(
                  label: l10n.female,
                  icon: Icons.female_rounded,
                  selected: draft.gender == 'Female',
                  onTap: () => ref
                      .read(profileDraftProvider.notifier)
                      .update((d) => d.copyWith(gender: 'Female')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _pickDob(draft),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.dateOfBirth,
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                helperText: l10n.minAgeNote,
              ),
              child: Text(dobText),
            ),
          ),
          const SizedBox(height: 16),
          SearchablePickerField(
            label: l10n.motherTongue,
            value: draft.motherTongue,
            options: MasterData.motherTongues,
            onSelected: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(motherTongue: v)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: draft.maritalStatus,
            decoration: InputDecoration(labelText: l10n.maritalStatus),
            items: MasterData.maritalStatuses
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(maritalStatus: v ?? 'Never Married')),
          ),
        ],
      ),
    );
  }

  Widget _stepEducationCareer(
      BuildContext context, ProfileDraft draft, AppLocalizations l10n) {
    return SectionCard(
      title: l10n.stepEducationCareer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchablePickerField(
            label: l10n.qualification,
            value: draft.qualification,
            options: MasterData.qualifications,
            onSelected: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(qualification: v)),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: draft.employedIn,
            decoration: InputDecoration(labelText: l10n.employedIn),
            items: MasterData.employedInOptions
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(employedIn: v ?? 'Private Sector')),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _occupationCtrl,
            decoration: InputDecoration(labelText: l10n.occupation),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: draft.annualIncome,
            decoration: InputDecoration(labelText: l10n.annualIncome),
            items: MasterData.annualIncomes
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(annualIncome: v ?? '₹15L - ₹20L')),
          ),
          const SizedBox(height: 14),
          SearchablePickerField(
            label: l10n.workLocation,
            value: draft.workCity,
            options: MasterData.cities,
            onSelected: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(workCity: v)),
          ),
          const SizedBox(height: 16),
          Text(
            '${l10n.heightLabel}: ${MasterData.formatHeight(draft.heightCm)}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Slider(
            min: 140,
            max: 205,
            divisions: 65,
            value: draft.heightCm.toDouble(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(heightCm: v.round())),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: draft.diet,
            decoration: InputDecoration(labelText: l10n.dietLabel),
            items: MasterData.diets
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(diet: v ?? 'Vegetarian')),
          ),
        ],
      ),
    );
  }

  Widget _stepFamilyAbout(
      BuildContext context, ProfileDraft draft, AppLocalizations l10n) {
    return SectionCard(
      title: l10n.stepFamilyAbout,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: draft.familyType,
            decoration: InputDecoration(labelText: l10n.familyType),
            items: MasterData.familyTypes
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(familyType: v ?? 'Nuclear')),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: draft.familyValues,
            decoration: InputDecoration(labelText: l10n.familyValues),
            items: MasterData.familyValues
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(familyValues: v ?? 'Traditional')),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: draft.familyStatus,
            decoration: InputDecoration(labelText: l10n.familyStatus),
            items: MasterData.familyStatuses
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .update((d) => d.copyWith(familyStatus: v ?? 'Upper Middle Class')),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _fatherCtrl,
            decoration: InputDecoration(labelText: l10n.fathersOccupation),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _motherCtrl,
            decoration: InputDecoration(labelText: l10n.mothersOccupation),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CounterTile(
                  label: l10n.brothers,
                  count: draft.brothers,
                  onChanged: (v) => ref
                      .read(profileDraftProvider.notifier)
                      .update((d) => d.copyWith(brothers: v)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CounterTile(
                  label: l10n.sisters,
                  count: draft.sisters,
                  onChanged: (v) => ref
                      .read(profileDraftProvider.notifier)
                      .update((d) => d.copyWith(sisters: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nativeCtrl,
            decoration: InputDecoration(labelText: l10n.nativePlace),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _aboutMeCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.aboutMe,
              hintText: 'Share values, hobbies, and expectations gracefully.',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _aboutFamilyCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.aboutFamily,
              hintText: 'Briefly describe your family background & traditions.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepPhotoPreferences(
      BuildContext context, ProfileDraft draft, AppLocalizations l10n) {
    return Column(
      children: [
        SectionCard(
          title: l10n.photoPrivacy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _photoUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Profile Photo URL (Optional)',
                  prefixIcon: Icon(Icons.photo_camera_outlined),
                ),
              ),
              const SizedBox(height: 12),
              RadioGroup<PhotoPrivacyOption>(
                groupValue: draft.photoPrivacy,
                onChanged: (v) {
                  if (v == null) return;
                  ref
                      .read(profileDraftProvider.notifier)
                      .update((d) => d.copyWith(photoPrivacy: v));
                },
                child: Column(
                  children: PhotoPrivacyOption.values
                      .map(
                        (opt) => RadioListTile<PhotoPrivacyOption>(
                          value: opt,
                          contentPadding: EdgeInsets.zero,
                          title: Text(photoPrivacyLabel(opt)),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: l10n.partnerPreferences,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preferred Age Range: ${draft.partnerAgeMin} – ${draft.partnerAgeMax} yrs',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              RangeSlider(
                min: 18,
                max: 50,
                divisions: 32,
                values: RangeValues(
                  draft.partnerAgeMin.toDouble(),
                  draft.partnerAgeMax.toDouble(),
                ),
                onChanged: (r) => ref.read(profileDraftProvider.notifier).update(
                      (d) => d.copyWith(
                        partnerAgeMin: r.start.round(),
                        partnerAgeMax: r.end.round(),
                      ),
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Preferred Height: ${MasterData.formatHeight(draft.partnerHeightMinCm)} – ${MasterData.formatHeight(draft.partnerHeightMaxCm)}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              RangeSlider(
                min: 140,
                max: 205,
                divisions: 65,
                values: RangeValues(
                  draft.partnerHeightMinCm.toDouble(),
                  draft.partnerHeightMaxCm.toDouble(),
                ),
                onChanged: (r) => ref.read(profileDraftProvider.notifier).update(
                      (d) => d.copyWith(
                        partnerHeightMinCm: r.start.round(),
                        partnerHeightMaxCm: r.end.round(),
                      ),
                    ),
              ),
              const SizedBox(height: 12),
              SearchablePickerField(
                label: 'Preferred Religion',
                value: draft.partnerReligion,
                options: ['Any', ...MasterData.religions],
                onSelected: (v) => ref
                    .read(profileDraftProvider.notifier)
                    .update((d) => d.copyWith(partnerReligion: v)),
              ),
              const SizedBox(height: 12),
              SearchablePickerField(
                label: 'Preferred Mother Tongue',
                value: draft.partnerMotherTongue,
                options: ['Any', ...MasterData.motherTongues],
                onSelected: (v) => ref
                    .read(profileDraftProvider.notifier)
                    .update((d) => d.copyWith(partnerMotherTongue: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Screen 07 extracted as a reusable widget (also directly testable in widget tests).
/// Dynamically adapts fields by religion: Hindu shows Rasi/Nakshatra/Dosham/Gotra;
/// Muslim & Christian hide Hindu horoscope fields completely.
class ReligionCulturalStepForm extends StatelessWidget {
  const ReligionCulturalStepForm({
    super.key,
    required this.draft,
    required this.subCasteCtrl,
    required this.gotraCtrl,
    required this.jamatCtrl,
    required this.dioceseCtrl,
    required this.onUpdate,
  });

  final ProfileDraft draft;
  final TextEditingController subCasteCtrl;
  final TextEditingController gotraCtrl;
  final TextEditingController jamatCtrl;
  final TextEditingController dioceseCtrl;
  final void Function(ProfileDraft Function(ProfileDraft)) onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final religion = draft.religion;

    return SectionCard(
      title: l10n.stepReligionCulture,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.religion, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MasterData.religions
                .map(
                  (rel) => ChoiceChip(
                    key: Key('religion_chip_$rel'),
                    label: Text(rel),
                    selected: religion == rel,
                    onSelected: (_) => onUpdate((d) => d.copyWith(religion: rel)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.openToAllCommunities),
            value: draft.openToAllCommunities,
            onChanged: (v) => onUpdate((d) => d.copyWith(openToAllCommunities: v)),
          ),
          const SizedBox(height: 8),

          // Dynamic religion-specific fields
          if (religion == 'Hindu') ...[
            if (!draft.openToAllCommunities) ...[
              SearchablePickerField(
                label: l10n.casteCommunity,
                value: draft.caste,
                options: MasterData.hinduCommunities,
                onSelected: (v) => onUpdate((d) => d.copyWith(caste: v)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: subCasteCtrl,
                decoration: InputDecoration(labelText: l10n.subCaste),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: gotraCtrl,
                decoration: InputDecoration(labelText: l10n.gotra),
              ),
              const SizedBox(height: 14),
            ],
            SearchablePickerField(
              label: l10n.rasi,
              value: draft.rasi,
              options: MasterData.rasis,
              onSelected: (v) => onUpdate((d) => d.copyWith(rasi: v)),
            ),
            const SizedBox(height: 14),
            SearchablePickerField(
              label: l10n.nakshatra,
              value: draft.nakshatra,
              options: MasterData.nakshatras,
              onSelected: (v) => onUpdate((d) => d.copyWith(nakshatra: v)),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: draft.dosham,
              decoration: InputDecoration(labelText: l10n.dosham),
              items: MasterData.doshamOptions
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => onUpdate((d) => d.copyWith(dosham: v ?? 'None')),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.horoscopeAvailable),
              value: draft.horoscopeAvailable,
              onChanged: (v) => onUpdate((d) => d.copyWith(horoscopeAvailable: v)),
            ),
          ] else if (religion == 'Muslim') ...[
            SearchablePickerField(
              label: l10n.sect,
              value: draft.sect,
              options: MasterData.muslimSects,
              onSelected: (v) => onUpdate((d) => d.copyWith(sect: v)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: jamatCtrl,
              decoration: InputDecoration(labelText: l10n.jamatDivision),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: draft.religiousPractice,
              decoration: InputDecoration(labelText: l10n.religiousPractice),
              items: MasterData.muslimPracticeLevels
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) =>
                  onUpdate((d) => d.copyWith(religiousPractice: v ?? 'Moderate')),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: draft.halalPreference,
              decoration: InputDecoration(labelText: l10n.halalPreference),
              items: const ['Yes', 'Strictly Halal', 'Flexible']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => onUpdate((d) => d.copyWith(halalPreference: v ?? 'Yes')),
            ),
          ] else if (religion == 'Christian') ...[
            SearchablePickerField(
              label: l10n.denomination,
              value: draft.denomination,
              options: MasterData.christianDenominations,
              onSelected: (v) => onUpdate((d) => d.copyWith(denomination: v)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: dioceseCtrl,
              decoration: InputDecoration(labelText: l10n.dioceseParish),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: draft.churchInvolvement,
              decoration: InputDecoration(labelText: l10n.churchInvolvement),
              items: const ['Very Active', 'Regular', 'Occasional', 'Spiritual']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) =>
                  onUpdate((d) => d.copyWith(churchInvolvement: v ?? 'Regular')),
            ),
          ] else if (religion == 'Sikh') ...[
            SearchablePickerField(
              label: l10n.sikhCommunity,
              value: draft.sikhCommunity,
              options: MasterData.sikhCommunities,
              onSelected: (v) => onUpdate((d) => d.copyWith(sikhCommunity: v)),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: draft.turbanPreference,
              decoration: InputDecoration(labelText: l10n.turbanPreference),
              items: const ['Amritdhari', 'Turban / Keshdhari', 'Mona / Non-Turban', 'No Preference']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => onUpdate(
                  (d) => d.copyWith(turbanPreference: v ?? 'Turban / Keshdhari')),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.gurdwaraValues,
              decoration: InputDecoration(labelText: l10n.gurdwaraValues),
              onChanged: (v) => onUpdate((d) => d.copyWith(gurdwaraValues: v)),
            ),
          ] else if (religion == 'Jain') ...[
            SearchablePickerField(
              label: l10n.jainSect,
              value: draft.jainSect,
              options: MasterData.jainSects,
              onSelected: (v) => onUpdate((d) => d.copyWith(jainSect: v)),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.jainSubSect,
              decoration: InputDecoration(labelText: l10n.jainSubSect),
              onChanged: (v) => onUpdate((d) => d.copyWith(jainSubSect: v)),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.jainDietPreference),
              value: draft.jainStrictVeg,
              onChanged: (v) => onUpdate((d) => d.copyWith(jainStrictVeg: v)),
            ),
          ] else ...[
            TextFormField(
              initialValue: draft.heritage,
              decoration: InputDecoration(labelText: l10n.heritageLabel),
              onChanged: (v) => onUpdate((d) => d.copyWith(heritage: v)),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.culturalValues,
              decoration: InputDecoration(labelText: l10n.culturalValues),
              onChanged: (v) => onUpdate((d) => d.copyWith(culturalValues: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: selected ? InaiColors.primaryLight : InaiColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? InaiColors.primary : InaiColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? InaiColors.primary : InaiColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? InaiColors.primary : InaiColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  const _CounterTile({
    required this.label,
    required this.count,
    required this.onChanged,
  });

  final String label;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: InaiColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: InaiColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Row(
            children: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: count > 0 ? () => onChanged(count - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
              ),
              Text('$count', style: Theme.of(context).textTheme.titleSmall),
              IconButton(
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: count < 10 ? () => onChanged(count + 1) : null,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
