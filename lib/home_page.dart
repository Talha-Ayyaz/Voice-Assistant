import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:voice_assistant/ai_service.dart';
import 'package:voice_assistant/feature_box.dart';
import 'package:voice_assistant/pallete.dart';

class HomePage extends StatefulWidget{
  const HomePage({
    super.key
});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
 final speechToText = SpeechToText();
 final flutterTts = FlutterTts();

 bool speechEnabled = false;
 String lastWords = '';
 final GeminiService geminiService = GeminiService();
 String? generatedContent;
 String? generatedImageUrl;
 int start = 200;
 int delay = 200;
  @override
  void initState() {
    super.initState();
    initSpeechToText();
  }

  Future<void> initSpeechToText() async{
    await speechToText.initialize();
    setState(() {});
  }

  Future<void> startListening() async {
   await speechToText.listen(onResult: onSpeechResult);
   setState(() {});
  }

  Future<void> stopListening() async {
   await speechToText.stop();
   setState(() {});
  }

 void onSpeechResult(SpeechRecognitionResult result) {
   if (result.finalResult) {
     setState(() {
       lastWords = result.recognizedWords;
     });
   }
 }


 Future<void> systemSpeak(String content) async{
    await flutterTts.speak(content);
  }

  @override
  void dispose() {
    super.dispose();
    speechToText.stop();
    flutterTts.stop();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BounceInDown(
            child: Text('Talha')
        ),
        centerTitle: true,
        leading: Icon(Icons.menu),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            //assistant
            ZoomIn(
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                            color: Pallete.assistantCircleColor,
                            shape: BoxShape.circle
                        ),
                      ),
                    ),
                    Container(
                      height: 123,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                              image: AssetImage(
                                  'assets/images/virtualAssistant.png'
                              )
                          )
                      ),
                    )
                  ],
                ),
            ),
            //chat bubble
            FadeInRight(
                child: Visibility(
                  visible: generatedImageUrl == null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10
                    ),
                    margin: const EdgeInsets.symmetric(horizontal: 40).copyWith(top: 30),
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: Pallete.borderColor
                        ),
                        borderRadius: BorderRadius.circular(20).copyWith(topLeft: Radius.zero)
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        generatedContent == null ? 'Hey There, what task can I do for you?' : generatedContent!,
                        style: TextStyle(
                            color: Pallete.mainFontColor,
                            fontSize: generatedContent == null ? 25 : 18,
                            fontFamily: 'Cera Pro'
                        ),
                      ),
                    ),
                  ),
                ),
            ),
            //text
            if(generatedImageUrl != null) Padding(
              padding: const EdgeInsets.all(10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(generatedImageUrl!),
              )
            ),
            SlideInLeft(
              child: Visibility(
                visible: generatedContent == null && generatedImageUrl == null,
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(top: 10, left: 22),
                  child: Text(
                    'Here are a few features',
                    style: TextStyle(
                      fontFamily: 'Cera Pro',
                      fontSize: 20,
                      color: Pallete.mainFontColor,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),
            ),
            //features list
            Visibility(
              visible: generatedContent == null && generatedImageUrl == null,
              child: Column(
                children: [
                  SlideInLeft(
                      delay: Duration(milliseconds: start),
                      child: const FeatureBox(
                          color: Pallete.firstSuggestionBoxColor,
                          header: 'Gemini',
                          description: 'A smarter way to stay organized and informed with ChatGPT'
                      ),
                  ),
                  SlideInLeft(
                    delay: Duration(milliseconds: start + delay),
                    child: const FeatureBox(
                        color: Pallete.secondSuggestionBoxColor,
                        header: 'Generative AI',
                        description: 'Get inspired and stay creative with your personal assistant powered by Gemini'
                    ),
                  ),
                  SlideInLeft(
                    delay: Duration(milliseconds: start + 2*delay),
                    child: const FeatureBox(
                        color: Pallete.thirdSuggestionBoxColor,
                        header: 'Smart Voice Assistant',
                        description: 'Get the best of both worlds with a voice assistant powered by Gemini'
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
      floatingActionButton: ZoomIn(
        delay: Duration(milliseconds: start + 3*delay),
          child: FloatingActionButton(
            onPressed: () async{
              if(await speechToText.hasPermission && speechToText.isNotListening) {
                await startListening();
              } else if(speechToText.isListening) {
                final speech = await geminiService.isArtPromptAPI(lastWords);
                if(speech.contains('https')) {
                  generatedImageUrl = speech;
                  generatedContent = null;
                  setState(() {});
                } else {
                  generatedImageUrl = null;
                  generatedContent = speech;
                  setState(() {});
                  await systemSpeak(speech);
                }
                await systemSpeak(speech);
                await stopListening();
              } else {
                initSpeechToText();
              }
            },
            child: Icon(speechToText.isListening? Icons.stop : Icons.mic),
            backgroundColor: Pallete.firstSuggestionBoxColor,
          ),
      )
    );
  }
}