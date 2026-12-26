
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

enum ComplaintType { text, voice }

enum VoiceComplaintLanguage {
  english('English', 'Recorded clip', 'Streetlights', 'Ward 12'),
  hindi('हिन्दी', 'रिकॉर्ड की गई क्लिप', 'स्ट्रीटलाइट्स', 'वार्ड 12'),
  malayalam(
    'മലയാളം',
    'റെക്കോർഡ് ചെയ്ത ക്ലിപ്പ്',
    'തെരുവ് വിളക്കുകൾ',
    'വാർഡ് 12',
  );

  const VoiceComplaintLanguage(
    this.label,
    this.clipPillLabel,
    this.detectedCategory,
    this.detectedWard,
  );

  final String label;
  final String clipPillLabel;
  final String detectedCategory;
  final String detectedWard;
}

class ComplaintRegisterPage extends StatefulWidget {
  const ComplaintRegisterPage({super.key});

  @override
  State<ComplaintRegisterPage> createState() =>
      _ComplaintRegisterPageState();
}

class _ComplaintRegisterPageState
    extends State<ComplaintRegisterPage> {

  static const Color navy = Color(0xFF064E78);
  static const Color darkNavy = Color(0xFF043D5E);
  static const Color pageBg = Color(0xFFF6F7FA);
  static const Color borderColor = Color(0xFFE4E8EF);
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);

  ComplaintType selectedType = ComplaintType.text;

  VoiceComplaintLanguage selectedLanguage =
      VoiceComplaintLanguage.english;

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  final TextEditingController locationController =
      TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  List<XFile> complaintImages = [];

  static const int maxImages = 5;

  String? selectedCategory;
  String? selectedPriority;

  bool isRecording = false;
  bool isSubmitting = false;

  int elapsedSeconds = 0;
  int ticketSequence = 4822;

  String? registeredTicket;

  Timer? recordTimer;

  static const List<String> categories = [
    'Road and Transportation',
    'Streetlights',
    'Water Supply',
    'Waste Management',
    'Drainage',
    'Electricity',
    'Public Safety',
    'Other',
  ];

  static const List<String> priorities = [
    'Low',
    'Medium',
    'High',
    'Emergency',
  ];

  static const List<double> waveHeights = [
    14, 22, 30, 18, 36, 26, 40, 24, 38,
    20, 34, 28, 22, 16, 26, 18, 14,
  ];

  static const Map<VoiceComplaintLanguage, String> transcripts = {
    VoiceComplaintLanguage.english:
        'The streetlight near Gandhi Chowk Bus Stand on MG Road has been flickering and off since last evening, making the crossing dark.',

    VoiceComplaintLanguage.hindi:
        'एमजी रोड पर गांधी चौक बस स्टैंड के पास स्ट्रीटलाइट कल शाम से बंद है।',

    VoiceComplaintLanguage.malayalam:
        'എം.ജി റോഡിൽ ഗാന്ധി ചൗക്ക് ബസ് സ്റ്റാൻഡിന് സമീപമുള്ള തെരുവുവിളക്ക് ഇന്നലെ വൈകുന്നേരം മുതൽ പ്രവർത്തിക്കുന്നില്ല.',
  };

  @override
  void dispose() {
    recordTimer?.cancel();

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();

    super.dispose();
  }

  String get formattedTimer {
    final minutes =
        (elapsedSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds =
        (elapsedSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  // VOICE RECORDING

  void toggleRecording() {
    if (isRecording) {
      recordTimer?.cancel();

      setState(() {
        isRecording = false;
      });

      return;
    }

    setState(() {
      isRecording = true;
      elapsedSeconds = 0;
      registeredTicket = null;
    });

    recordTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (elapsedSeconds >= 120) {
          timer.cancel();

          setState(() {
            isRecording = false;
          });

          showMessage('Maximum recording time reached');

          return;
        }

        setState(() {
          elapsedSeconds++;
        });
      },
    );
  }

  void reRecord() {
    recordTimer?.cancel();

    setState(() {
      isRecording = false;
      elapsedSeconds = 0;
      registeredTicket = null;
    });

    toggleRecording();
  }

  // IMAGE UPLOAD

  Future<void> pickImagesFromGallery() async {
    if (complaintImages.length >= maxImages) {
      showMessage('You can upload a maximum of 5 photos');
      return;
    }

    try {
      final List<XFile> images =
          await imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (!mounted || images.isEmpty) return;

      final remaining = maxImages - complaintImages.length;

      setState(() {
        complaintImages.addAll(images.take(remaining));
        registeredTicket = null;
      });

      if (images.length > remaining) {
        showMessage('Only 5 photos are allowed');
      }
    } catch (e) {
      showMessage('Unable to select images');
    }
  }

  Future<void> captureComplaintPhoto() async {
    if (complaintImages.length >= maxImages) {
      showMessage('You can upload a maximum of 5 photos');
      return;
    }

    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          complaintImages.add(image);
          registeredTicket = null;
        });
      }
    } catch (e) {
      showMessage('Unable to capture photo');
    }
  }

  void removeComplaintPhoto(int index) {
    setState(() {
      complaintImages.removeAt(index);
      registeredTicket = null;
    });
  }

  void showImagePickerOptions() {
    if (complaintImages.length >= maxImages) {
      showMessage('You can upload a maximum of 5 photos');
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Upload Complaint Photo',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: navy,
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    pickImagesFromGallery();
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.camera_alt,
                    color: navy,
                  ),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    captureComplaintPhoto();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // SUBMIT COMPLAINT

  Future<void> submitComplaint() async {
    if (isSubmitting) return;

    if (selectedType == ComplaintType.text) {
      if (titleController.text.trim().isEmpty ||
          descriptionController.text.trim().isEmpty ||
          locationController.text.trim().isEmpty ||
          selectedCategory == null ||
          selectedPriority == null) {
        showMessage('Please complete all complaint details');
        return;
      }
    } else {
      if (elapsedSeconds == 0) {
        showMessage('Please record your voice complaint first');
        return;
      }

      if (isRecording) {
        showMessage('Please stop recording before submitting');
        return;
      }
    }

    recordTimer?.cancel();
    setState(() {
      isRecording = false;
      isSubmitting = true;
    });

    try {
      final isText = selectedType == ComplaintType.text;
      final langName = selectedLanguage == VoiceComplaintLanguage.hindi
          ? 'Hindi'
          : (selectedLanguage == VoiceComplaintLanguage.malayalam
              ? 'Malayalam'
              : 'English');
      final transcriptText = transcripts[selectedLanguage] ?? '';

      final res = await ApiService.createComplaint(
        type: isText ? 'text' : 'voice',
        category: isText ? selectedCategory! : 'Streetlights',
        title: isText
            ? titleController.text.trim()
            : 'Voice Complaint ($langName)',
        description: isText
            ? descriptionController.text.trim()
            : transcriptText,
        location: isText
            ? locationController.text.trim()
            : (ApiClient.instance.currentUser?['ward'] ?? 'Ward 12 — Shivaji Nagar')
                .toString(),
        priority: isText ? selectedPriority! : 'High',
        language: langName,
        durationSeconds: elapsedSeconds,
        transcript: transcriptText,
        photos: complaintImages,
      );

      if (!mounted) return;
      final complaint = res['complaint'] as Map<String, dynamic>?;
      final ticket = (complaint?['ticketId'] ?? '#GRV-$ticketSequence').toString();

      setState(() {
        registeredTicket = ticket;
        ticketSequence++;
      });

      showMessage('Complaint registered successfully: $ticket');
    } on ApiException catch (e) {
      showMessage(e.message);
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  // SNACKBAR

  void showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // INPUT DECORATION

  InputDecoration fieldDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
      prefixIcon: Icon(
        icon,
        color: navy,
        size: 19,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: navy,
          width: 1.5,
        ),
      ),
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1E22),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 440,
            ),
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pageBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          buildHeader(),

                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Choose Complaint Type',
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                buildComplaintSelector(),

                                const SizedBox(height: 20),

                                if (selectedType ==
                                    ComplaintType.text)
                                  buildTextComplaint()
                                else
                                  buildVoiceComplaint(),

                                if (registeredTicket != null) ...[
                                  const SizedBox(height: 15),
                                  buildSuccessBanner(),
                                ],

                                const SizedBox(height: 20),

                                buildSubmitButton(),

                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const AppBottomNavBar(
                    selectedIndex:
                        AppNavigation.complaintsTab,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // HEADER

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [navy, darkNavy],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 23,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NagarSeva',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    Text(
                      'Ward 12 • Public Grievance',
                      style: TextStyle(
                        color: Color(0xFFC7DFEE),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.account_balance_outlined,
                color: Colors.white,
                size: 25,
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Register a Complaint',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Connect with your local authority and report '
            'your problems easily.',
            style: TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // COMPLAINT TYPE SELECTOR

  Widget buildComplaintSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          selectorButton(
            'Text Complaint',
            Icons.edit_document,
            ComplaintType.text,
          ),

          const SizedBox(width: 5),

          selectorButton(
            'Voice Complaint',
            Icons.mic_none_rounded,
            ComplaintType.voice,
          ),
        ],
      ),
    );
  }

  Widget selectorButton(
    String title,
    IconData icon,
    ComplaintType type,
  ) {
    final selected = selectedType == type;

    return Expanded(
      child: InkWell(
        onTap: () {
          recordTimer?.cancel();

          setState(() {
            selectedType = type;
            isRecording = false;
            registeredTicket = null;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 5,
          ),
          decoration: BoxDecoration(
            color: selected ? navy : Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : textSecondary,
                size: 22,
              ),

              const SizedBox(height: 6),

              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? Colors.white : textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TEXT COMPLAINT

  Widget buildTextComplaint() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Submit Your Complaint',
          style: TextStyle(
            fontSize: 16,
            color: textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Provide details about the problem you are facing.',
          style: TextStyle(
            fontSize: 11,
            color: textSecondary,
          ),
        ),

        const SizedBox(height: 18),

        fieldLabel('Complaint Category'),

        DropdownButtonFormField<String>(
          value: selectedCategory,
          isExpanded: true,
          decoration: fieldDecoration(
            'Select category',
            Icons.category_outlined,
          ),
          items: categories.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 12),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => selectedCategory = value);
          },
        ),

        const SizedBox(height: 17),

        fieldLabel('Complaint Title'),

        TextField(
          controller: titleController,
          decoration: fieldDecoration(
            'Enter complaint title',
            Icons.edit_outlined,
          ),
        ),

        const SizedBox(height: 17),

        fieldLabel('Complaint Description'),

        TextField(
          controller: descriptionController,
          maxLines: 5,
          maxLength: 1000,
          decoration: fieldDecoration(
            'Describe your problem in detail...',
            Icons.description_outlined,
          ),
        ),

        const SizedBox(height: 8),

        fieldLabel('Complaint Location'),

        TextField(
          controller: locationController,
          decoration: fieldDecoration(
            'Enter street, area or ward',
            Icons.location_on_outlined,
          ),
        ),

        const SizedBox(height: 17),

        fieldLabel('Complaint Priority'),

        DropdownButtonFormField<String>(
          value: selectedPriority,
          isExpanded: true,
          decoration: fieldDecoration(
            'Select priority',
            Icons.flag_outlined,
          ),
          items: priorities.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 12),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => selectedPriority = value);
          },
        ),

        const SizedBox(height: 16),

        buildPhotoUploadSection(),

        privacyCard(),
      ],
    );
  }

  // VOICE COMPLAINT

  Widget buildVoiceComplaint() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Voice Complaint',
          style: TextStyle(
            fontSize: 16,
            color: textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Speak in your preferred language to report your issue.',
          style: TextStyle(
            fontSize: 11,
            color: textSecondary,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Select Language',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: VoiceComplaintLanguage.values.map((lang) {
            final selected = selectedLanguage == lang;

            return InkWell(
              onTap: () {
                setState(() => selectedLanguage = lang);
              },
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? navy : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: selected ? navy : borderColor,
                  ),
                ),
                child: Text(
                  lang.label,
                  style: TextStyle(
                    color: selected ? Colors.white : textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 18),

        buildRecorderCard(),

        const SizedBox(height: 16),

        buildTranscriptCard(),

        const SizedBox(height: 16),

        buildPhotoUploadSection(),

        privacyCard(),

        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          height: 43,
          child: OutlinedButton.icon(
            onPressed: reRecord,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Re-record audio'),
            style: OutlinedButton.styleFrom(
              foregroundColor: navy,
              backgroundColor: Colors.white,
              side: const BorderSide(color: borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // PHOTO UPLOAD SECTION

  Widget buildPhotoUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('Upload Complaint Photos'),

        const Text(
          'Upload photos as evidence of your complaint '
          '(Maximum 5 photos).',
          style: TextStyle(
            fontSize: 11,
            color: textSecondary,
          ),
        ),

        const SizedBox(height: 12),

        InkWell(
          onTap: showImagePickerOptions,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: navy,
                style: BorderStyle.solid,
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  color: navy,
                  size: 35,
                ),

                SizedBox(height: 8),

                Text(
                  'Add Complaint Photos',
                  style: TextStyle(
                    color: navy,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Choose from gallery or capture using camera',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (complaintImages.isNotEmpty) ...[
          const SizedBox(height: 15),

          Text(
            'Uploaded Photos (${complaintImages.length}/5)',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(
              complaintImages.length,
              (index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(complaintImages[index].path),
                        width: 95,
                        height: 95,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 95,
                            height: 95,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image),
                          );
                        },
                      ),
                    ),

                    Positioned(
                      right: 4,
                      top: 4,
                      child: InkWell(
                        onTap: () => removeComplaintPhoto(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],

        const SizedBox(height: 18),
      ],
    );
  }

  // VOICE RECORDER CARD

  Widget buildRecorderCard() {
    final activeBars = isRecording
        ? waveHeights.length
        : elapsedSeconds == 0
            ? 0
            : (waveHeights.length * 0.7).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E0FC),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  isRecording
                      ? 'Recording'
                      : selectedLanguage.clipPillLabel,
                  style: const TextStyle(
                    color: Color(0xFF5D4EA8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                formattedTimer,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                waveHeights.length,
                (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 3.2,
                      height: waveHeights[index],
                      decoration: BoxDecoration(
                        color: index < activeBars
                            ? navy
                            : const Color(0xFFD5DCE6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),

          InkWell(
            onTap: toggleRecording,
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isRecording ? Colors.red : navy,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: navy.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                isRecording
                    ? Icons.stop_rounded
                    : Icons.mic_none_rounded,
                color: Colors.white,
                size: 27,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            isRecording
                ? 'Recording in progress. Tap stop when finished.'
                : 'Tap the microphone to start recording up to 2 minutes.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // TRANSCRIPT CARD

  Widget buildTranscriptCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.text_snippet_outlined,
                color: navy,
                size: 20,
              ),

              SizedBox(width: 8),

              Text(
                'Transcript Preview',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F5FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              transcripts[selectedLanguage]!,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Color(0xFF374151),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: infoBox(
                  'Category',
                  selectedLanguage.detectedCategory,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: infoBox(
                  'Ward',
                  selectedLanguage.detectedWard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget infoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textSecondary,
              fontSize: 10,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // COMMON FIELD LABEL

  Widget fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // PRIVACY CARD

  Widget privacyCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: navy,
            size: 21,
          ),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'Your complaint details will be handled '
              'according to the application privacy policy.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SUCCESS BANNER

  Widget buildSuccessBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F4EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF9FD6B6),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF156D43),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              'Complaint registered successfully!\n'
              'Ticket ID: $registeredTicket\n'
              'Photos attached: ${complaintImages.length}',
              style: const TextStyle(
                color: Color(0xFF145335),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SUBMIT BUTTON

  Widget buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 49,
      child: ElevatedButton.icon(
        onPressed: submitComplaint,
        icon: const Icon(
          Icons.send_outlined,
          size: 18,
        ),
        label: Text(
          selectedType == ComplaintType.text
              ? 'Submit Text Complaint'
              : 'Submit Voice Complaint',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}
