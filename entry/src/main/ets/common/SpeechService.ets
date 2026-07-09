import { speechRecognizer, textToSpeech } from '@kit.CoreSpeechKit';
import { abilityAccessCtrl, PermissionRequestResult } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

export class SpeechService {
  private static srEngine: speechRecognizer.SpeechRecognitionEngine | null = null;
  private static ttsEngine: textToSpeech.TextToSpeechEngine | null = null;
  private static sessionId: string = '';
  private static isListening: boolean = false;

  static async startListening(
    ctx: Context,
    onResult: (text: string) => void,
    onError: (msg: string) => void
  ): Promise<void> {
    if (SpeechService.isListening) { return; }

    // Request microphone permission at runtime
    const atManager = abilityAccessCtrl.createAtManager();
    try {
      const permResult = await atManager.requestPermissionsFromUser(ctx, ['ohos.permission.MICROPHONE']);
      if (permResult.authResults[0] !== 0) {
        onError('需要麦克风权限');
        return;
      }
    } catch (_e) {
      // Permission request failed, try anyway
    }

    SpeechService.sessionId = `session_${Date.now()}`;
    const srParams: speechRecognizer.CreateEngineParams = {
      language: 'zh-CN',
      online: 0  // 0=online (cloud), 1=offline (device)
    };
    try {
      SpeechService.srEngine = await speechRecognizer.createEngine(srParams);
    } catch (err) {
      const e = err as BusinessError;
      onError(`语音引擎启动失败(${e.code}): ${e.message}`);
      return;
    }

    const self = SpeechService;
    const listener: speechRecognizer.RecognitionListener = {
      onStart: (_sid: string, _msg: string): void => { /* started */ },
      onEvent: (_sid: string, _code: number, _msg: string): void => { /* event */ },
      onResult: (_sid: string, result: speechRecognizer.SpeechRecognitionResult): void => {
        if (result && result.result && result.isFinal) {
          onResult(result.result);
        }
      },
      onComplete: (_sid: string, _msg: string): void => {
        self.isListening = false;
      },
      onError: (_sid: string, _code: number, msg: string): void => {
        self.isListening = false;
        onError(msg || '识别失败');
      }
    };
    SpeechService.srEngine.setListener(listener);

    const startParams: speechRecognizer.StartParams = {
      sessionId: SpeechService.sessionId,
      audioInfo: {
        audioType: 'pcm',
        sampleRate: 16000,
        soundChannel: 1,
        sampleBit: 16
      }
    };
    SpeechService.srEngine.startListening(startParams);
    SpeechService.isListening = true;
  }

  static stopListening(): void {
    if (SpeechService.srEngine && SpeechService.isListening) {
      SpeechService.srEngine.cancel(SpeechService.sessionId);
      SpeechService.isListening = false;
    }
  }

  static async speak(text: string): Promise<void> {
    if (!text) { return; }

    const ttsParams: textToSpeech.CreateEngineParams = {
      language: 'zh-CN',
      person: 0,
      online: 0
    };
    SpeechService.ttsEngine = await textToSpeech.createEngine(ttsParams);

    const ttsListener: textToSpeech.SpeakListener = {
      onStart: (_rid: string, _resp: textToSpeech.StartResponse): void => { },
      onComplete: (_rid: string, _resp: textToSpeech.CompleteResponse): void => { },
      onStop: (_rid: string, _resp: textToSpeech.StopResponse): void => { },
      onError: (_rid: string, _code: number, _msg: string): void => { }
    };
    SpeechService.ttsEngine.setListener(ttsListener);

    const speakParams: textToSpeech.SpeakParams = {
      requestId: `tts_${Date.now()}`
    };
    SpeechService.ttsEngine.speak(text, speakParams);
  }
}
