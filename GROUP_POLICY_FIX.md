# Grup İlkesi Sorunu - Çözüm

Bu proje, Windows ve grup politikası tarafından kısıtlı ortamda çalışmaktadır. `flutter.bat` ve `cmd.exe` engellenmektedir. 

## ✅ Çözüm

VS Code terminalinde **Dart SDK'sını doğrudan** kullanın:

### Pub Get (Bağımlılıkları İndir)
```powershell
C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe pub get
```

### Pub Upgrade (Bağımlılıkları Güncelle)
```powershell
C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe pub upgrade
```

### Code Analyze (Kod Analiz)
```powershell
C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe analyze
```

### Code Format (Kodu Formatla)
```powershell
C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe format lib/ test/
```

## 🔧 PowerShell Alias Oluştur (İsteğe Bağlı)

Terminal'de aşağıdaki komutu çalıştırarak kalıcı bir alias oluşturun:

1. PowerShell profil dosyasını açın - terminal'de yazın:
```powershell
code $PROFILE
```

2. Dosyanın sonuna aşağıdakileri ekleyin:
```powershell
Set-Alias -Name dart -Value C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe
```

3. Dosyayı kaydedin ve PowerShell'i yeniden başlatın.

Bundan sonra sadece şunu yazabilirsiniz:
```powershell
dart pub get
```

## 📋 VS Code Ayarları

`.vscode/settings.json` ve `.vscode/tasks.json` dosyaları otomatik olarak yapılandırılmıştır. Eğer Flutter extension'ı kullanmak istiyorsanız, projeyi yeniden yükleyin:

- View → Command Palette → `Flutter: Change Device` (cihaz seçmek için)
- View → Command Palette → `Dart: Analyze All Files` (analiz için)

## 📚 İlişkili Kaynaklar

- [Dart CLI Documentation](https://dart.dev/tools/dart-tool)
- [Flutter Documentation](https://flutter.dev/docs)
