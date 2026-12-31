
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/complaint_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/widgets/app_page_header.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum ComplaintType { text, voice }

enum VoiceComplaintLanguage {
  english('English', 'English', 'en_IN', 'Recorded clip', 'Streetlights', 'Ward 12'),
  tamil(
    '\u0BA4\u0BAE\u0BBF\u0BB4\u0BCD',
    'Tamil',
    'ta_IN',
    '\u0BAA\u0BA4\u0BBF\u0BB5\u0BC1 \u0B9A\u0BC6\u0BAF\u0BCD\u0BAF\u0BAA\u0BCD\u0BAA\u0B9F\u0BCD\u0B9F \u0B95\u0BBF\u0BB3\u0BBF\u0BAA\u0BCD',
    '\u0BA4\u0BC6\u0BB0\u0BC1\u0BB5\u0BBF\u0BB3\u0B95\u0BCD\u0B95\u0BC1\u0B95\u0BB3\u0BCD',
    '\u0BB5\u0BBE\u0BB0\u0BCD\u0B9F\u0BC1 12',
  ),
  malayalam(
    '\u0D2E\u0D32\u0D2F\u0D3E\u0D33\u0D02',
    'Malayalam',
    'ml_IN',
    '\u0D31\u0D46\u0D15\u0D4D\u0D15\u0D4B\u0D7C\u0D21\u0D4D \u0D1A\u0D46\u0D2F\u0D4D\u0D24 \u0D15\u0D4D\u0D32\u0D3F\u0D2A\u0D4D\u0D2A\u0D4D',
    '\u0D24\u0D46\u0D30\u0D41\u0D35\u0D4D \u0D35\u0D3F\u0D33\u0D15\u0D4D\u0D15\u0D41\u0D15\u0D7E',
    '\u0D35\u0D3E\u0D7C\u0D21\u0D4D 12',
  ),
  hindi(
    '\u0939\u093F\u0928\u094D\u0926\u0940',
    'Hindi',
    'hi_IN',
    '\u0930\u093F\u0915\u0949\u0930\u094D\u0921 \u0915\u0940 \u0917\u0908 \u0915\u094D\u0932\u093F\u092A',
    '\u0938\u094D\u091F\u094D\u0930\u0940\u091F\u0932\u093E\u0907\u091F\u094D\u0938',
    '\u0935\u093E\u0930\u094D\u0921 12',
  );

  const VoiceComplaintLanguage(
    this.label,
    this.apiName,
    this.localeId,
    this.clipPillLabel,
    this.detectedCategory,
    this.detectedWard,
  );

  final String label;
  final String apiName;
  final String localeId;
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

  final TextEditingController voiceTranscriptController =
      TextEditingController();

  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;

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
    VoiceComplaintLanguage.tamil:
        '\u0B8E\u0BAE\u0BCD.\u0B9C\u0BBF. \u0B9A\u0BBE\u0BB2\u0BC8\u0BAF\u0BBF\u0BB2\u0BCD \u0B89\u0BB3\u0BCD\u0BB3 \u0B95\u0BBE\u0BA8\u0BCD\u0BA4\u0BBF \u0B9A\u0BCC\u0B95\u0BCD \u0BAA\u0BC7\u0BB0\u0BC1\u0BA8\u0BCD\u0BA4\u0BC1 \u0BA8\u0BBF\u0BB1\u0BC1\u0BA4\u0BCD\u0BA4\u0BAE\u0BCD \u0B85\u0BB0\u0BC1\u0B95\u0BC7 \u0BA4\u0BC6\u0BB0\u0BC1\u0BB5\u0BBF\u0BB3\u0B95\u0BCD\u0B95\u0BC1 \u0BA8\u0BC7\u0BB1\u0BCD\u0BB1\u0BC1 \u0BAE\u0BBE\u0BB2\u0BC8 \u0BAE\u0BC1\u0BA4\u0BB2\u0BCD \u0B8E\u0BB0\u0BBF\u0BAF\u0BBE\u0BAE\u0BB2\u0BCD \u0B89\u0BB3\u0BCD\u0BB3\u0BA4\u0BC1.',
    VoiceComplaintLanguage.malayalam:
        '\u0D0E\u0D02.\u0D1C\u0D3F \u0D31\u0D4B\u0D21\u0D3F\u0D7D \u0D17\u0D3E\u0D28\u0D4D\u0D27\u0D3F \u0D1A\u0D57\u0D15\u0D4D\u0D15\u0D4D \u0D2C\u0D38\u0D4D \u0D38\u0D4D\u0D31\u0D4D\u0D31\u0D3E\u0D7B\u0D21\u0D3F\u0D28\u0D4D \u0D38\u0D2E\u0D40\u0D2A\u0D2E\u0D41\u0D33\u0D4D\u0D33 \u0D24\u0D46\u0D30\u0D41\u0D35\u0D4D \u0D35\u0D3F\u0D33\u0D15\u0D4D\u0D15\u0D4D \u0D07\u0D28\u0D4D\u0D28\u0D32\u0D46 \u0D35\u0D48\u0D15\u0D41\u0D28\u0D4D\u0D28\u0D47\u0D30\u0D02 \u0D2E\u0D41\u0D24\u0D7D \u0D2A\u0D4D\u0D30\u0D35\u0D7C\u0D24\u0D4D\u0D24\u0D3F\u0D15\u0D4D\u0D15\u0D41\u0D28\u0D4D\u0D28\u0D3F\u0D32\u0D4D\u0D32.',
    VoiceComplaintLanguage.hindi:
        '\u090F\u092E\u091C\u0940 \u0930\u094B\u0921 \u092A\u0930 \u0917\u093E\u0902\u0927\u0940 \u091A\u094C\u0915 \u092C\u0938 \u0938\u094D\u091F\u0948\u0902\u0921 \u0915\u0947 \u092A\u093E\u0938 \u0938\u094D\u091F\u094D\u0930\u0940\u091F\u0932\u093E\u0907\u091F \u0915\u0932 \u0936\u093E\u092E \u0938\u0947 \u092C\u0902\u0926 \u0939\u0948\u0964',
  };

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    recordTimer?.cancel();
    _speech.stop();

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    voiceTranscriptController.dispose();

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

  Future<void> toggleRecording() async {
    if (isRecording) {
      recordTimer?.cancel();
      await _speech.stop();

      if (!mounted) return;
      setState(() {
        isRecording = false;
      });

      return;
    }

    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') &&
              mounted &&
              isRecording) {
            recordTimer?.cancel();
            setState(() => isRecording = false);
          }
        },
        onError: (error) {
          if (mounted && isRecording) {
            recordTimer?.cancel();
            setState(() => isRecording = false);
            showMessage('Voice error: ${error.errorMsg}');
          }
        },
      );
    }

    if (!mounted) return;
    setState(() {
      isRecording = true;
      elapsedSeconds = 0;
      registeredTicket = null;
      voiceTranscriptController.clear();
    });

    if (_speechAvailable) {
      String? resolvedLocaleId;
      try {
        final locales = await _speech.locales();
        final wanted = selectedLanguage.localeId.toLowerCase();
        final langPrefix = wanted.split('_').first;
        final exact = locales.where((l) => l.localeId.toLowerCase() == wanted);
        if (exact.isNotEmpty) {
          resolvedLocaleId = exact.first.localeId;
        } else {
          final prefixMatch = locales.where(
            (l) => l.localeId.toLowerCase().startsWith(langPrefix),
          );
          if (prefixMatch.isNotEmpty) {
            resolvedLocaleId = prefixMatch.first.localeId;
          }
        }
      } catch (_) {}

      await _speech.listen(
        localeId: resolvedLocaleId,
        listenFor: const Duration(minutes: 2),
        pauseFor: const Duration(seconds: 30),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenMode: ListenMode.dictation,
        ),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            voiceTranscriptController.text = result.recognizedWords;
            voiceTranscriptController.selection = TextSelection.fromPosition(
              TextPosition(offset: voiceTranscriptController.text.length),
            );
          });
        },
      );
    } else {
      showMessage(
        'Microphone speech recognition unavailable. You can type in Transcript Preview below.',
      );
    }

    recordTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (elapsedSeconds >= 120) {
          timer.cancel();
          await _speech.stop();

          if (!mounted) return;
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

  Future<void> reRecord() async {
    recordTimer?.cancel();
    await _speech.stop();

    if (!mounted) return;
    setState(() {
      isRecording = false;
      elapsedSeconds = 0;
      registeredTicket = null;
      voiceTranscriptController.clear();
    });

    await toggleRecording();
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

      if (voiceTranscriptController.text.trim().isEmpty) {
        showMessage('Please speak or type your complaint in Transcript Preview');
        return;
      }
    }

    recordTimer?.cancel();
    setState(() {
      isRecording = false;
      isSubmitting = true;
    });

    final isText = selectedType == ComplaintType.text;
    final langName = selectedLanguage.apiName;
    final transcriptText = voiceTranscriptController.text.trim().isNotEmpty
        ? voiceTranscriptController.text.trim()
        : (transcripts[selectedLanguage] ?? '');
    final ward = context.read<AuthProvider>().ward;
    final complaintProvider = context.read<ComplaintProvider>();
    final dashboardProvider = context.read<DashboardProvider>();

    final res = await complaintProvider.createComplaint(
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
          : (ward.isNotEmpty ? ward : 'Ward'),
      priority: isText ? selectedPriority! : 'High',
      language: langName,
      durationSeconds: elapsedSeconds,
      transcript: transcriptText,
      photos: complaintImages,
    );

    if (!mounted) return;
    setState(() => isSubmitting = false);
    if (res != null) {
      final complaint = res['complaint'] as Map<String, dynamic>?;
      final ticket =
          (complaint?['ticketId'] ?? '#GRV-$ticketSequence').toString();

      setState(() {
        registeredTicket = ticket;
        ticketSequence++;
      });

      await complaintProvider.fetchComplaints();
      await dashboardProvider.loadDashboard();
      if (!mounted) return;
      showMessage('Complaint registered successfully: $ticket');
      AppNavigation.switchTab(context, AppNavigation.homeTab);
    } else {
      showMessage(complaintProvider.error ?? 'Failed to register complaint');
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
        fontSize: 13.5,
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
      backgroundColor: const Color(0xFFF6F7FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: double.infinity),
            child: Container(
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: pageBg,
                borderRadius: BorderRadius.zero,
                boxShadow: const [],
              ),
              clipBehavior: Clip.none,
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
    final ward = context.watch<AuthProvider>().ward;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardTopBar(
          showBack: true,
          subtitle: ward.isNotEmpty ? '$ward \u2022 Public Grievance' : null,
          showNotificationBell: true,
        ),
        const DashboardBannerCard(
          title: 'Register a Complaint',
          subtitle:
              'Connect with your local authority and report your problems easily.',
          icon: Icons.report_problem_outlined,
        ),
      ],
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
                  fontSize: 13,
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
            fontSize: 13,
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
                style: const TextStyle(fontSize: 13.5),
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
                style: const TextStyle(fontSize: 13.5),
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
            fontSize: 13,
            color: textSecondary,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Select Language',
          style: TextStyle(
            fontSize: 14,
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
                setState(() {
                  selectedLanguage = lang;
                });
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
                    fontSize: 13.5,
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
            fontSize: 13,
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
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Choose from gallery or capture using camera',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 12,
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
              fontSize: 13.5,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                formattedTimer,
                style: const TextStyle(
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
                boxShadow: const [],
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
              fontSize: 13,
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
          Row(
            children: [
              const Icon(
                Icons.text_snippet_outlined,
                color: navy,
                size: 20,
              ),

              const SizedBox(width: 8),

              const Expanded(
                child: Text(
                  'Transcript Preview',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),

              if (isRecording)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Listening...',
                    style: TextStyle(
                      color: Color(0xFF15803D),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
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
            child: TextField(
              controller: voiceTranscriptController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: 'Speak or edit your complaint transcript...',
              ),
              style: const TextStyle(
                fontSize: 13.5,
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
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 13,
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
          fontSize: 14,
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
                fontSize: 13,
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
                fontSize: 13.5,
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
            fontSize: 14,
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
