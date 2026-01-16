import 'package:flutter/material.dart';
import 'package:flutter_sound/public/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_recorder.dart';
import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/data/api/emotion_detection.dart';
import 'package:mentalcare/data/model/emotion_model.dart';
import 'package:mentalcare/main.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camera/camera.dart';
import 'dart:io';

/// INPUT TYPES
enum EmotionInputType {
  text,
  audio,
  image,
}

class EmotionDetectionController extends GetxController {
  /// UI STATES
  RxInt selectedIndex = 0.obs;
  RxBool isAnalyzing = false.obs;
  RxBool showResult = false.obs;
  RxBool isRecording = false.obs;
  RxBool isCameraOn = false.obs;

  /// RESULT
  RxString detectedEmotion = "".obs;
  RxString emotionNote = "".obs;
  RxInt emotionId = 0.obs;

  /// USER
  RxInt userId = 0.obs;

  /// DATA
  var emotions = <Emotion>[].obs;
  var loading = false.obs;

  File? recordedAudioFile;


  /// CONTROLLERS
  FlutterSoundRecorder? _recorder;
  CameraController? cameraController;
  TextEditingController textController = TextEditingController();

  /// GEMINI API
  static const String apiKey = "AIzaSyD6k0-cf0TDl4uRZHojxIXQyjkZxGEckI4";

    final LinearGradient primaryGradient = const LinearGradient(
    colors: [Color(0xFF8E8CD8), Color(0xFF8EDACD)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  void onInit() async {
    super.onInit();
    _recorder = FlutterSoundRecorder();
    await _recorder!.openRecorder();
    await loadUserId();
  }

  @override
  void onClose() {
    _recorder?.closeRecorder();
    cameraController?.dispose();
    textController.dispose();
    super.onClose();
  }

  Future<void> loadUserId() async {
    try {
      final storage = LocalStorageService();
      final userData = await storage.getUserData();
      if (userData['id'] != null) {
        userId.value = userData['id'];
      }
    } catch (e) {
      debugPrint('Error loading user ID: $e');
    }
  }

    void toggleCamera() async {
  if (cameraController == null) return;

  final lensDirection = cameraController!.description.lensDirection;
  
  CameraDescription newCamera;
  if (lensDirection == CameraLensDirection.front) {
    newCamera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back);
  } else {
    newCamera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front);
  }

   startCamera([newCamera]); 
 
}

Future<void> analyzeEmotion({
  required EmotionInputType type,
}) async {
  isAnalyzing.value = true;
  showResult.value = false;

  try {
    String inputText = "";

    switch (type) {
      case EmotionInputType.text:
        debugPrint("Emotion analysis using TEXT input");
        if (textController.text.trim().isEmpty) {
          isAnalyzing.value = false;
          return;
        }
        inputText = textController.text.trim();
        break;

      case EmotionInputType.audio:
        debugPrint("Emotion analysis using AUDIO input");
        inputText = await _extractTextFromAudio();
        break;

      case EmotionInputType.image:
        debugPrint("Emotion analysis using IMAGE input");
        inputText = await _extractTextFromImage();
        break;
    }

    if (inputText.isEmpty) {
      throw Exception("No emotion detected");
    }

    detectedEmotion.value = await detectEmotion(inputText);
    await getEmotion(detectedEmotion.value);

  } catch (e) {
    detectedEmotion.value = "unknown";
    debugPrint("Emotion analysis error: $e");
  } finally {
    isAnalyzing.value = false;
    showResult.value = true;
    textController.clear();
  }
}

Future<void> toggleRecording() async {
  if (isRecording.value) {
    // STOP recording
    final path = await _recorder!.stopRecorder();
    isRecording.value = false;

    if (path != null) {
      recordedAudioFile = File(path);
      await analyzeEmotionFromAudio(recordedAudioFile!);
    }
  } else {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      Get.snackbar(
        "Permission Denied",
        "Microphone permission required",
      );
      return;
    }

    await _recorder!.startRecorder(
      toFile: 'audio.aac', 
      codec: Codec.aacADTS,
    );

    isRecording.value = true;
  }
}

  Future<String> _extractTextFromAudio() async {
    await Future.delayed(const Duration(seconds: 2));
    return "I feel anxious and overwhelmed today";
  }

  void startCamera(List<CameraDescription> cameras) async {
    if (cameras.isEmpty) return;

    final frontCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await cameraController!.initialize();
    isCameraOn.value = true;
  }

  void stopCamera() {
    cameraController?.dispose();
    isCameraOn.value = false;
  }

  Future<String> _extractTextFromImage() async {
    if (!isCameraOn.value || cameraController == null) return "";

    final XFile picture = await cameraController!.takePicture();
    debugPrint("Captured image: ${picture.path}");

    await Future.delayed(const Duration(seconds: 2));
    return "I look sad and tired";
  }

  static Future<String> detectEmotion(String text) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
    );

    final prompt = """
You are an emotion classification expert.
Analyze the emotion expressed in the sentence below.
Return ONLY one primary emotion word.

Sentence:
"$text"

Emotion:
""";

    final response = await model.generateContent([Content.text(prompt)]);
    return response.text?.trim() ?? "unknown";
  }

  Future<void> getEmotion(String emotionName) async {
    try {
      loading.value = true;
      final api = EmotionDetectionApi();
      final result = await api.getemotion(emotionName);

      if (result.result != null) {
        detectedEmotion.value = result.result['emotion'] ?? '';
        emotionNote.value = result.result['note'] ?? '';
        emotionId.value = result.result['id'] ?? 0;

        if (emotionId.value != 0) {
          await insertEmotion();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch emotion');
    } finally {
      loading.value = false;
    }
  }

  Future<void> insertEmotion() async {
    try {
      final api = EmotionDetectionApi();
      await api.insertemotion(emotionId.value, userId.value);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save emotion');
    }
  }

  void changeTab(int index) {
    selectedIndex.value = index;
  }


  Future<XFile?> captureImage() async {
  if (!isCameraOn.value || cameraController == null) return null;

  try {
    final image = await cameraController!.takePicture();
    debugPrint("Image captured: ${image.path}");
    return image;
  } catch (e) {
    debugPrint("Camera capture error: $e");
    return null;
  }
}


Future<void> analyzeEmotionFromImage(XFile image) async {
  isAnalyzing.value = true;
  showResult.value = false;

  try {
    final emotion = await detectEmotionFromImage(image);
    detectedEmotion.value = emotion;
    await getEmotion(emotion);

  } catch (e) {
    detectedEmotion.value = "unknown";
    debugPrint("Emotion analysis error: $e");
  } finally {
    isAnalyzing.value = false;
    showResult.value = true;
  }
}




static Future<String> detectEmotionFromImage(XFile image) async {
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
  );

  final imageBytes = await File(image.path).readAsBytes();

  final prompt = '''
You are a facial emotion recognition expert.

Analyze the human face in the image.
Detect the PRIMARY facial emotion only.

Return ONLY ONE WORD from this list:
happy, sad, angry, fear, surprise, disgust, neutral

Emotion:
''';

  final response = await model.generateContent([
    Content.multi([
      TextPart(prompt),
      DataPart('image/jpeg', imageBytes),
    ])
  ]);

  return response.text?.trim().toLowerCase() ?? "unknown";
}

Future<void> analyzeEmotionFromAudio(File audioFile) async {
  isAnalyzing.value = true;
  showResult.value = false;

  try {
    final text = await speechToText(audioFile);

    if (text.isEmpty) {
      throw Exception("No speech detected");
    }

    print('audio to text: $text');

    final emotion = await detectEmotionFromText(text);
    detectedEmotion.value = emotion;

    print(detectedEmotion.value);
    await getEmotion(emotion);

  } catch (e) {
    detectedEmotion.value = "unknown";
    debugPrint("Audio emotion error: $e");
  } finally {
    isAnalyzing.value = false;
    showResult.value = true;
  }
}

static Future<String> speechToText(File audioFile) async {
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
  );

  final audioBytes = await audioFile.readAsBytes();

  final prompt = '''
Convert this human speech to text accurately.
Ignore background noise.
Return ONLY the spoken words.
''';

  final response = await model.generateContent([
    Content.multi([
      TextPart(prompt),
      DataPart('audio/wav', audioBytes),
    ])
  ]);

  return response.text?.trim() ?? "";
}

static Future<String> detectEmotionFromText(String text) async {
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
  );

  final prompt = '''
You are an emotion classification expert.

Analyze the emotional tone of the speech.
Return ONLY ONE emotion from:
happy, sad, angry, fear, surprise, disgust, neutral

Speech:
"$text"

Emotion:
''';

  final response = await model.generateContent([Content.text(prompt)]);
  return response.text?.trim().toLowerCase() ?? "unknown";
}


}
