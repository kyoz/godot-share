<h1 align="center">
  <br>
  <img src="./icon.png" alt="Godot Share" width=512>
  <br>
  Godot Share Plugin
  <br>
</h1>

<h4 align="center">Godot plugin to share texts, images or both. Supports Godot 3 & 4</a>.</h4>

<p align="center">
  <a href="https://github.com/kyoz/godot-share/releases">
    <img src="https://img.shields.io/github/v/tag/kyoz/godot-share?label=Version&style=flat-square">
  </a>
  <span>&nbsp</span>
  <a href="https://github.com/kyoz/godot-share/actions">
    <img src="https://img.shields.io/github/actions/workflow/status/kyoz/godot-share/release.yml?label=Build&style=flat-square&color=00ad06">
  </a>
  <span>&nbsp</span>
  <a href="https://github.com/kyoz/godot-share/releases">
    <img src="https://img.shields.io/github/downloads/kyoz/godot-share/total?style=flat-square&label=Downloads&color=de3f00">
  </a>
  <span>&nbsp</span>
  <img src="https://img.shields.io/github/stars/kyoz/godot-share?style=flat-square&color=c99e00">
  <span>&nbsp</span>
  <img src="https://img.shields.io/github/license/kyoz/godot-share?style=flat-square&color=fc7b03">
</p>

<p align="center">
  <a href="#about">About</a> •
  <a href="#installation">Installation</a> •
  <a href="#usage">Usage</a> •
  <a href="#api">API</a> •
  <a href="#contribute">Contribute</a> •
  <a href="https://github.com/kyoz/godot-share/releases">Downloads</a> 
</p>

<p align="center">
  <img src="./demo.jpg" style="max-width: 580px; border-radius: 24px">
</p>

# About

This plugin allows you to share texts, images or both of them (Android/iOS). There is also an advanced method allowing you to save an image to the user's phone.

Built using automation scripts combined with CI/CD to help speed up the release progress as well as the release of hotfixes which save some of our time.

Supports Godot 3 & 4.

# Installation

Download the plugin from [Releases](https://github.com/kyoz/godot-share/releases). Choose the files that match your Godot version:

- `android-template-<godot version>.zip` for Android
- `ios-template-<godot version>.zip` for iOS

Then follow the guide for your version: [Godot 4.2+](#godot-42) or [Godot 3.x, 4.0, 4.1](#godot-3x-40-41).

## Godot 4.2+

### Android

1. Extract the Android zip to the root folder of your project (where `project.godot` is).
2. Open `Project > Project Settings > Plugins` and enable `Share`.
3. Open `Project > Install Android Build Template...` and install it, if you haven't yet.
4. Open `Project > Export...`, select your Android preset and enable `Use Gradle Build`.

> **Upgrading from an old version?** Remove `Share.gdap` and `share-release.aar` from `android/plugins` first, or the build can fail because of duplicate classes. Your code stays the same, but update the autoload file and the iOS plugin together, because `saveImageToGallery()` on iOS changed a bit.

### iOS

1. Extract the iOS zip to `ios/plugins` in your project.
2. Open `Project > Export...`, select your iOS preset and enable `Share` in the `Plugins` section.

### Autoload

1. Download [Share.gd](./autoload/godot_4/Share.gd) and put it in your project, for example `autoload/Share.gd`.
2. Open `Project > Project Settings > Globals > Autoload` (or the `Autoload` tab on older versions) and add it with the name `Share`.

Your project should look like this:

```
your_project/
├── addons/
│   └── share/
│       ├── share-release.aar
│       ├── share_export_plugin.gd
│       └── plugin.cfg
├── autoload/
│   └── Share.gd
├── ios/
│   └── plugins/
│       └── share/
│           ├── share.debug.a
│           ├── share.gdip
│           └── share.release.a
└── project.godot
```

Now go to [Usage](#usage).

## Godot 3.x, 4.0, 4.1

### Android

1. Install the Android build template, and enable the [custom/Gradle build](https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html) in your Android export preset.
2. Extract the Android zip to `android/plugins` in your project.
3. In your Android export preset, enable the `Share` plugin.

### iOS

1. Extract the iOS zip to `ios/plugins` in your project.
2. Enable the `Share` plugin in your iOS export preset.

### Autoload

Download the autoload file for [Godot 3](./autoload/godot_3/Share.gd) or [Godot 4](./autoload/godot_4/Share.gd), then add it to your project's Autoload list with the name `Share`.

# Usage

An `autoload` script is provided for easier use of this plugin.

Download [autoload file](./autoload) (match your Godot version). Add it to your project `autoload` list.

Then you can easily use the plugin anywhere with:

```gdscript
Share.init()

Share.shareText(title, subject, content)
Share.shareImage(image_path, title, subject, content)

# Godot 3
Share.connect("on_error", self, "_on_error")

# Godot 4
Share.on_error.connect(_on_error)
```

"Why do I have to call `init()`?"  
Well, if you don't want to, you can change `init()` to `_ready()` in the `autoload` file. But in my experience, when using a lot of plugins, initializing all plugins on `_ready()` is not a good idea. This way, you can choose whenever to initialize the plugin e.g. when showing a loading scene, etc.

For more details, see [examples](./example/)

# API

## Methods

```gdscript
shareText(title, subject, content)
shareImage(image_path, title, subject, content)
shareCapturedScreen(title, subject, content)

# Advanced function, read Caution section below
saveImageToGallery(image_path)
```

**Notes**:

- Title and Subject are based on app support, like Gmail, Youtube, etc. Not every app suports them. You should focus on the content.

- All shared images must be inside your `User Data Folder`. You can easily get that folder path with `OS.get_user_data_dir()`. Make sure to save your images to that folder before sharing, or else this won't work. See [examples](./example/) for more details.

**Caution**:

`saveImageToGallery()` is an advanced feature that I added in case someone needs it. It's great if the player can save ingame images to their phone. But there's something you must do in order to use it, or else it will result in crashing or unwanted behavior.

To use `saveImageToGallery()`:

- Android: Make sure you enabled "Allow Write Permission" in Android's export preset.
- iOS: Add these to your `GameInfo.plist`, feel free to change the message.

```
<key>NSPhotoLibraryAddUsageDescription</key>
<string>To save screen capture image to your gallery</string>
```

And that's all, I've handled the permission request, premission checking process, etc. Call `saveImageToGallery(image_path)` and that's it.

Lastly, I've tried to make the process simple by requesting only neccessary permission(s). This is not a plugin to work with file, so it has some week points.  
For example, on some Android phones, there will be no need to ask for permission, you can save an image directly to `Download`. But when you open Gallery, the image will not be displayed immediately, it will take some moments. You can try to jump between albums until the image appears. (Depending on different Android models, the refresh rate of Gallery varies. Sometimes it's instant, other times not so fast)

## Signals

```gdscript
signal on_error(error_code)  # something's gone wrong, returning error_code
signal on_saved_to_gallery() # emits when the image is really saved, `on_error` if not
```

## Error Codes

> `ERROR_SHARE_CAPTURE_SCREEN`

This rarely happens. Might be because you shared a captured image when the game was on other heavy tasks and couldn't handle this process. 

> `ERROR_SAVE_TO_GALLERY`

Might happen if the image was damaged, user's device has run out of storage, or the user didn't allow to add photos (iOS).

> `ERROR_IMAGE_FILE`

The shared image was damaged, not found or not inside your `User Data Folder`. Rarely happens.

> `ERROR_UNKNOWN`

Unknown error. View Logcat (Android) or XCode debug (iOS) for more information.

# Contribute

I want to help contribute to the Godot community so I create these plugins. I've prepared almost everything to help simplify and speed up the development and release progress.

With only one command, you can build and release this plugin. Read [DEVELOP.md](./DEVELOP.md) for more information.

If you find bugs, please open issues.

If you have time to fix bugs or improve the plugins, please open PR. It's always welcomed and appreciated.

# License

MIT © [Kyoz](mailto:banminkyoz@gmail.com)