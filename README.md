# Digi Vincent: EE471 Mini Project 4

A Flutter mobile app that lets you chat with **Digi Vincent**, a digital
Vincent van Gogh, and paint with him. It extends the web app of Mini
Project 3 into a full-stack solution with a local AI server and a cloud
server.

| Repository | Role |
|---|---|
| [mini-project-4](https://github.com/OzilikO/mini-project-4) (this repo) | Flutter app for Android |
| [mini-project-4-backend-local](https://github.com/OzilikO/mini-project-4-backend-local) | Backend server 1: Flask on the computer, runs the chatbot and Stable Diffusion |
| [mini-project-4-backend-cloud](https://github.com/OzilikO/mini-project-4-backend-cloud) | Backend server 2: Django in Docker on an Azure VM, image resolution and grayscale, with CI/CD |

## How it works

```
                      same Wi-Fi / hotspot (http://192.168.x.x:5000)
 Phone (Flutter) ─────────────────────────────────────────────► Backend server 1 (computer)
   voice -> text on the phone        POST /api/chat   {message, history} -> {reply}     SmolLM2-360M-Instruct
                                     POST /api/paint  {prompt} -> PNG image             Stable Diffusion v1.5

                      internet (http://VM-IP:8000)
 Phone (Flutter) ─────────────────────────────────────────────► Backend server 2 (Azure VM, Docker)
   colorize button                   POST /get/resolution    image -> {width, height}
                                     POST /convert/grayscale image -> grayscale PNG
```

## Features

| Part of the layout | What it does |
|---|---|
| Voice input button | Speech-to-text on the phone (`speech_to_text`); the words appear in the chat input box while you speak |
| Send message button | Sends the message and the recent chat to Backend server 1; both messages appear in the chat output box |
| Chat output box | `YOU:` and `VINCENT:` messages. A reply that contains a prompt has a **Use as prompt** button that copies it into the prompt box |
| Prompt input box + Paint button | Sends the prompt to Backend server 1; the painted image appears in the image output box (tap it for full screen) |
| colorize button | Sends the painted image to Backend server 2: shows its resolution and the grayscale copy. Press again to see the colors |
| Settings (gear icon) | Change the two server addresses, for example after switching to a hotspot |

## Project structure

```
lib/
  main.dart                      App start, provider + theme
  services/backend_api.dart      HTTP calls to both servers (LocalBackend, CloudBackend)
  services/server_settings.dart  Server addresses, saved on the phone
  state/studio_state.dart        App state (ChangeNotifier): chat, images, microphone
  ui/studio_page.dart            The screen: Art Studio and Chat Studio
  ui/header.dart                 Title, logo, settings dialog
  ui/art_studio.dart             Image output box, prompt box, colorize button
  ui/chat_studio.dart            Chat output box, mic, chat input box, send button
  ui/theme.dart                  Colors and styles
test/                            Widget test and API tests (with a mock HTTP client)
android/app/src/main/AndroidManifest.xml   Internet + microphone permissions, plain http allowed
```

## Run

1. Start Backend server 1 on the computer (see the `mini-project-4-backend-local` README).
   The phone and the computer must be on the same network.
2. Connect the phone with USB debugging and run:

   ```bash
   flutter pub get
   flutter run
   ```

3. In the app, open the gear icon and enter the two addresses:
   `http://<computer IP>:5000` and `http://<VM IP>:8000`.

The defaults can also be set at build time:

```bash
flutter run --dart-define=LOCAL_URL=http://192.168.1.39:5000 --dart-define=CLOUD_URL=http://20.1.2.3:8000
```

## Tests

```bash
flutter analyze
flutter test
```
