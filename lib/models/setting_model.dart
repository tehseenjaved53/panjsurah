class SettingModel {
  final int id;
  final bool isVisible;
  final String titleEn;
  final String descriptionEn;
  final String buttonTextEn;
  final String footerTextEn;
  final String titleUr;
  final String descriptionUr;
  final String buttonTextUr;
  final String footerTextUr;
  final String paymentLink;
  final bool isGoogleDonation;
  final bool isDonationPk;
  final bool isPaypalDonation;
  final bool isFeedbackVisible;
  final String feedbackTitleEn;
  final String feedbackTitleUr;
  final String donationIconUrl;
  final String bismillahArabic;
  final int dataVersion;
  final int syncIntervalDays;

  SettingModel({
    required this.id,
    required this.isVisible,
    required this.titleEn,
    required this.descriptionEn,
    required this.buttonTextEn,
    required this.footerTextEn,
    required this.titleUr,
    required this.descriptionUr,
    required this.buttonTextUr,
    required this.footerTextUr,
    required this.paymentLink,
    required this.isGoogleDonation,
    required this.isDonationPk,
    required this.isPaypalDonation,
    required this.isFeedbackVisible,
    required this.feedbackTitleEn,
    required this.feedbackTitleUr,
    required this.donationIconUrl,
    required this.bismillahArabic,
    required this.dataVersion,
    required this.syncIntervalDays,
  });

  factory SettingModel.fromJson(Map<String, dynamic> json) {
    return SettingModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '1') ?? 1,
      isVisible: json['is_visible'] == true,
      titleEn: json['title_en']?.toString() ?? 'Support the App',
      descriptionEn: json['description_en']?.toString() ?? '',
      buttonTextEn: json['button_text_en']?.toString() ?? 'Contribute Voluntarily',
      footerTextEn: json['footer_text_en']?.toString() ?? 'Continue Without Donating',
      titleUr: json['title_ur']?.toString() ?? 'ایپ کی معاونت کریں',
      descriptionUr: json['description_ur']?.toString() ?? '',
      buttonTextUr: json['button_text_ur']?.toString() ?? 'اپنی خوشی سے تعاون کریں',
      footerTextUr: json['footer_text_ur']?.toString() ?? 'بغیر تعاون کے جاری رکھیں',
      paymentLink: json['payment_link']?.toString() ?? '',
      isGoogleDonation: json['is_google_donation'] == true,
      isDonationPk: json['is_donation_pk'] == true,
      isPaypalDonation: json['is_paypal_donation'] == true,
      isFeedbackVisible: json['is_feedback_visible'] == true,
      feedbackTitleEn: json['feedback_title_en']?.toString() ?? 'Report a Mistake',
      feedbackTitleUr: json['feedback_title_ur']?.toString() ?? 'غلطی کی نشاندہی کریں',
      donationIconUrl: json['donation_icon_url']?.toString() ?? 'https://edengoods.net/wp-content/uploads/gift1.png',
      bismillahArabic: json['bismillah_arabic']?.toString() ?? 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
      dataVersion: json['data_version'] is int ? json['data_version'] : int.tryParse(json['data_version']?.toString() ?? '1') ?? 1,
      syncIntervalDays: json['sync_interval_days'] is int ? json['sync_interval_days'] : int.tryParse(json['sync_interval_days']?.toString() ?? '3') ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'is_visible': isVisible,
      'title_en': titleEn,
      'description_en': descriptionEn,
      'button_text_en': buttonTextEn,
      'footer_text_en': footerTextEn,
      'title_ur': titleUr,
      'description_ur': descriptionUr,
      'button_text_ur': buttonTextUr,
      'footer_text_ur': footerTextUr,
      'payment_link': paymentLink,
      'is_google_donation': isGoogleDonation,
      'is_donation_pk': isDonationPk,
      'is_paypal_donation': isPaypalDonation,
      'is_feedback_visible': isFeedbackVisible,
      'feedback_title_en': feedbackTitleEn,
      'feedback_title_ur': feedbackTitleUr,
      'donation_icon_url': donationIconUrl,
      'bismillah_arabic': bismillahArabic,
      'data_version': dataVersion,
      'sync_interval_days': syncIntervalDays,
    };
  }

  factory SettingModel.defaultSettings() {
    return SettingModel(
      id: 1,
      isVisible: false,
      titleEn: 'Support the App',
      descriptionEn: 'This application is, and will always remain, completely free for all users.',
      buttonTextEn: 'Contribute Voluntarily',
      footerTextEn: 'Continue Without Donating',
      titleUr: 'ایپ کی معاونت کریں',
      descriptionUr: 'یہ ایپلیکیشن تمام صارفین کے لیے مکمل طور پر مفت ہے اور ہمیشہ رہے گی۔',
      buttonTextUr: 'اپنی خوشی سے تعاون کریں',
      footerTextUr: 'بغیر تعاون کے جاری رکھیں',
      paymentLink: 'https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&business=zubairrasheed777@gmail.com&currency_code=USD&item_name=Donation',
      isGoogleDonation: true,
      isDonationPk: false,
      isPaypalDonation: false,
      isFeedbackVisible: false,
      feedbackTitleEn: 'Report a Mistake',
      feedbackTitleUr: 'غلطی کی نشاندہی کریں',
      donationIconUrl: 'https://edengoods.net/wp-content/uploads/gift1.png',
      bismillahArabic: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
      dataVersion: 1,
      syncIntervalDays: 3,
    );
  }
}
