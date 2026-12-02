/// UI strings in two languages: Persian (default) and English.
/// The original app ships English; the Persian wording is the full
/// natural translation of the original's English l10n pool.
/// Call sites use `S.xxx` unchanged — each getter returns the string
/// for the current [locale] ('fa' or 'en').
class S {
  static String locale = 'fa';

  static void setLocale(String code) {
    locale = (code == 'en') ? 'en' : 'fa';
  }

  static String _t(String key) =>
      (locale == 'en' ? _en : _fa)[key] ?? _fa[key] ?? key;

  static String get appName => _t('appName');
  static String get homeSubtitle => _t('homeSubtitle');
  static String get compressVideos => _t('compressVideos');
  static String get totalVideos => _t('totalVideos');
  static String get totalSpaceSaved => _t('totalSpaceSaved');
  static String get history => _t('history');
  static String get settings => _t('settings');
  static String get home => _t('home');
  static String get selectVideo => _t('selectVideo');
  static String get selectAVideoToCompress => _t('selectAVideoToCompress');
  static String get selectMultiple => _t('selectMultiple');
  static String get preview => _t('preview');
  static String get fileSize => _t('fileSize');
  static String get duration => _t('duration');
  static String get resolution => _t('resolution');
  static String get custom => _t('custom');
  static String get quickCompress => _t('quickCompress');
  static String get fileSizeTab => _t('fileSizeTab');
  static String get resolutionTab => _t('resolutionTab');
  static String get compressionAmount => _t('compressionAmount');
  static String get low => _t('low');
  static String get medium => _t('medium');
  static String get high => _t('high');
  static String get customFileSize => _t('customFileSize');
  static String get sizeInMb => _t('sizeInMb');
  static String get targetSizeHint => _t('targetSizeHint');
  static String get whatsapp => _t('whatsapp');
  static String get gmailYahoo => _t('gmailYahoo');
  static String get outlook => _t('outlook');
  static String get save => _t('save');
  static String get saveToGallery => _t('saveToGallery');
  static String get share => _t('share');
  static String get shareAll => _t('shareAll');
  static String get shareApp => _t('shareApp');
  static String get open => _t('open');
  static String get play => _t('play');
  static String get cancel => _t('cancel');
  static String get delete => _t('delete');
  static String get deleteAll => _t('deleteAll');
  static String get deleteVideo => _t('deleteVideo');
  static String get rename => _t('rename');
  static String get close => _t('close');
  static String get back => _t('back');
  static String get ok => _t('ok');
  static String get compressing => _t('compressing');
  static String get videoCompressed => _t('videoCompressed');
  static String get videoSavedToGallery => _t('videoSavedToGallery');
  static String get fileSaved => _t('fileSaved');
  static String get couldNotOpenVideo => _t('couldNotOpenVideo');
  static String get errorSavingToGallery => _t('errorSavingToGallery');
  static String get errorRenaming => _t('errorRenaming');
  static String get unknownError => _t('unknownError');
  static String get fileNotFound => _t('fileNotFound');
  static String get videoNotFound => _t('videoNotFound');
  static String get loading => _t('loading');
  static String get galleryPermissionDenied => _t('galleryPermissionDenied');
  static String get couldNotGetVideoInfo => _t('couldNotGetVideoInfo');
  static String get savedFiles => _t('savedFiles');
  static String get fileSavedCount => _t('fileSavedCount');
  static String get noSavedVideos => _t('noSavedVideos');
  static String get emptyHistoryHint => _t('emptyHistoryHint');
  static String get deleteThisVideoQ => _t('deleteThisVideoQ');
  static String get deleteAllQ => _t('deleteAllQ');
  static String get rateApp => _t('rateApp');
  static String get language => _t('language');
  static String get appearance => _t('appearance');
  static String get persian => _t('persian');
  static String get selectLanguage => _t('selectLanguage');
  static String get theme => _t('theme');
  static String get selectTheme => _t('selectTheme');
  static String get light => _t('light');
  static String get dark => _t('dark');
  static String get system => _t('system');
  static String get followSystemTheme => _t('followSystemTheme');
  static String get alwaysUseDarkTheme => _t('alwaysUseDarkTheme');
  static String get alwaysUseLightTheme => _t('alwaysUseLightTheme');
  static String get resetSettings => _t('resetSettings');
  static String get resetSettingsQ => _t('resetSettingsQ');
  static String get privacyPolicy => _t('privacyPolicy');
  static String get about => _t('about');
  static String get version => _t('version');
  static String get privacyPolicyText => _t('privacyPolicyText');
  static String get compressionCancelled => _t('compressionCancelled');
  static String get original => _t('original');
  static String get compressed => _t('compressed');
  static String get saved => _t('saved');
  static String get viewInHistory => _t('viewInHistory');
  static String get byte => _t('byte');
  static String get kiloByte => _t('kiloByte');
  static String get megaByte => _t('megaByte');
  static String get gigaByte => _t('gigaByte');
  static String get framesPerSecond => _t('framesPerSecond');
  static String get english => _t('english');

  static const _fa = <String, String>{
    'appName': 'فشرده‌سازی ویدیو',
    'homeSubtitle': 'یک ویدیو از گالری انتخاب کنید تا فشرده و کوچک شود.',
    'compressVideos': 'فشرده‌سازی ویدیوها',
    'totalVideos': 'مجموع ویدیوها',
    'totalSpaceSaved': 'حجم آزادشده',
    'history': 'تاریخچه',
    'settings': 'تنظیمات',
    'home': 'خانه',
    'selectVideo': 'انتخاب ویدیو',
    'selectAVideoToCompress': 'یک ویدیو برای فشرده‌سازی انتخاب کنید',
    'selectMultiple': 'انتخاب چندتایی',
    'preview': 'پیش‌نمایش',
    'fileSize': 'حجم فایل',
    'duration': 'مدت',
    'resolution': 'وضوح',
    'custom': 'دلخواه',
    'quickCompress': 'فشرده سریع',
    'fileSizeTab': 'اندازه فایل',
    'resolutionTab': 'وضوح',
    'compressionAmount': 'میزان فشردگی',
    'low': 'کم',
    'medium': 'متوسط',
    'high': 'زیاد',
    'customFileSize': 'اندازه دلخواه فایل',
    'sizeInMb': 'اندازه به مگابایت',
    'targetSizeHint': 'اندازه نهایی را وارد کنید (مگابایت)',
    'whatsapp': 'واتساپ',
    'gmailYahoo': 'جیمیل، یاهو',
    'outlook': 'اوت‌لوک',
    'save': 'ذخیره',
    'saveToGallery': 'ذخیره در گالری',
    'share': 'اشتراک‌گذاری',
    'shareAll': 'اشتراک‌گذاری همه',
    'shareApp': 'معرفی برنامه',
    'open': 'باز کردن',
    'play': 'پخش',
    'cancel': 'لغو',
    'delete': 'حذف',
    'deleteAll': 'حذف همه',
    'deleteVideo': 'حذف ویدیو',
    'rename': 'تغییر نام',
    'close': 'بستن',
    'back': 'بازگشت',
    'ok': 'تأیید',
    'compressing': 'در حال فشرده‌سازی',
    'videoCompressed': 'ویدیو فشرده شد',
    'videoSavedToGallery': 'ویدیو در گالری ذخیره شد',
    'fileSaved': 'فایل ذخیره شد',
    'couldNotOpenVideo': 'ویدیو باز نشد',
    'errorSavingToGallery': 'خطا در ذخیره در گالری: ',
    'errorRenaming': 'خطا در تغییر نام: ',
    'unknownError': 'خطای ناشناخته',
    'fileNotFound': 'فایل یافت نشد',
    'videoNotFound': 'ویدیو یافت نشد',
    'loading': 'در حال بارگذاری...',
    'galleryPermissionDenied': 'دسترسی به گالری رد شد.',
    'couldNotGetVideoInfo': 'نمی‌توان اطلاعات ویدیو را گرفت',
    'savedFiles': 'فایل‌های ذخیره‌شده',
    'fileSavedCount': 'فایل ذخیره شد',
    'noSavedVideos': 'ویدیویی ذخیره نشده است',
    'emptyHistoryHint': 'ویدیوهای فشرده‌شده بعد از ذخیره، اینجا نمایش داده می‌شوند.',
    'deleteThisVideoQ': 'این ویدیو حذف شود؟',
    'deleteAllQ': 'همه ویدیوهای فشرده‌شده حذف شوند؟',
    'rateApp': 'امتیاز به برنامه',
    'language': 'زبان',
    'appearance': 'ظاهر',
    'persian': 'فارسی',
    'selectLanguage': 'انتخاب زبان',
    'theme': 'پوسته',
    'selectTheme': 'انتخاب پوسته',
    'light': 'روشن',
    'dark': 'تیره',
    'system': 'سیستم',
    'followSystemTheme': 'دنبال کردن پوسته سیستم',
    'alwaysUseDarkTheme': 'همیشه از پوسته تیره استفاده کن',
    'alwaysUseLightTheme': 'همیشه از پوسته روشن استفاده کن',
    'resetSettings': 'بازنشانی تنظیمات',
    'resetSettingsQ': 'تنظیمات بازنشانی شود؟',
    'privacyPolicy': 'حریم خصوصی',
    'about': 'درباره',
    'version': 'نسخه',
    'privacyPolicyText':
        'همه فشرده‌سازی‌ها ۱۰۰٪ روی خود دستگاه انجام می‌شود. ویدیوهای شما هرگز به هیچ سروری فرستاده نمی‌شوند. هیچ حسابی لازم نیست و هیچ داده‌ای جمع‌آوری نمی‌شود.',
    'compressionCancelled': 'فشرده‌سازی لغو شد',
    'original': 'اصلی',
    'compressed': 'فشرده‌شده',
    'saved': 'ذخیره شد',
    'viewInHistory': 'مشاهده در تاریخچه',
    'byte': 'بایت',
    'kiloByte': 'کیلوبایت',
    'megaByte': 'مگابایت',
    'gigaByte': 'گیگابایت',
    'framesPerSecond': 'فریم بر ثانیه',
    'english': 'English',
  };

  static const _en = <String, String>{
    'appName': 'Compress Video',
    'homeSubtitle': 'Select a video from the gallery to compress and reduce its size.',
    'compressVideos': 'Compress Videos',
    'totalVideos': 'Total videos',
    'totalSpaceSaved': 'Total space saved',
    'history': 'History',
    'settings': 'Settings',
    'home': 'Home',
    'selectVideo': 'Select Video',
    'selectAVideoToCompress': 'Select a video to compress',
    'selectMultiple': 'Select Multiple',
    'preview': 'Preview',
    'fileSize': 'File size',
    'duration': 'Duration',
    'resolution': 'Resolution',
    'custom': 'Custom',
    'quickCompress': 'Quick compress',
    'fileSizeTab': 'File size',
    'resolutionTab': 'Resolution',
    'compressionAmount': 'Compression amount',
    'low': 'Low',
    'medium': 'Medium',
    'high': 'High',
    'customFileSize': 'Custom file size',
    'sizeInMb': 'Size in MB',
    'targetSizeHint': 'Enter the final size (MB)',
    'whatsapp': 'WhatsApp',
    'gmailYahoo': 'Gmail, Yahoo',
    'outlook': 'Outlook',
    'save': 'Save',
    'saveToGallery': 'Save to Gallery',
    'share': 'Share',
    'shareAll': 'Share All',
    'shareApp': 'Share App',
    'open': 'Open',
    'play': 'Play',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'deleteAll': 'Delete All',
    'deleteVideo': 'Delete video',
    'rename': 'Rename',
    'close': 'Close',
    'back': 'Back',
    'ok': 'OK',
    'compressing': 'Compressing',
    'videoCompressed': 'Video compressed',
    'videoSavedToGallery': 'Video saved to gallery',
    'fileSaved': 'File Saved',
    'couldNotOpenVideo': 'Could not open video',
    'errorSavingToGallery': 'Error saving to gallery: ',
    'errorRenaming': 'Error renaming: ',
    'unknownError': 'Unknown error',
    'fileNotFound': 'File not found',
    'videoNotFound': 'Video not found',
    'loading': 'Loading...',
    'galleryPermissionDenied': 'Gallery access denied.',
    'couldNotGetVideoInfo': 'Could not get video info',
    'savedFiles': 'Saved Files',
    'fileSavedCount': 'File Saved',
    'noSavedVideos': 'No videos saved yet',
    'emptyHistoryHint': 'Compressed videos will appear here after saving.',
    'deleteThisVideoQ': 'Delete this video?',
    'deleteAllQ': 'Delete all compressed videos?',
    'rateApp': 'Rate App',
    'language': 'Language',
    'appearance': 'Appearance',
    'persian': 'Persian',
    'selectLanguage': 'Select language',
    'theme': 'Theme',
    'selectTheme': 'Select theme',
    'light': 'Light',
    'dark': 'Dark',
    'system': 'System',
    'followSystemTheme': 'Follow system theme',
    'alwaysUseDarkTheme': 'Always use dark theme',
    'alwaysUseLightTheme': 'Always use light theme',
    'resetSettings': 'Reset Settings',
    'resetSettingsQ': 'Reset settings?',
    'privacyPolicy': 'Privacy Policy',
    'about': 'About',
    'version': 'Version',
    'privacyPolicyText':
        'All compression is done 100% on your device. Your videos are never sent to any server. No account is needed and no data is collected.',
    'compressionCancelled': 'Compression cancelled',
    'original': 'Original',
    'compressed': 'Compressed',
    'saved': 'Saved',
    'viewInHistory': 'View in History',
    'byte': 'B',
    'kiloByte': 'KB',
    'megaByte': 'MB',
    'gigaByte': 'GB',
    'framesPerSecond': 'fps',
    'english': 'English',
  };
}
