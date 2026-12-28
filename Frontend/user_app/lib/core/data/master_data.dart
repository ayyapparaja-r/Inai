/// Curated Indian matrimonial master data used for searchable pickers & forms.
class MasterData {
  MasterData._();

  static const List<String> createdForOptions = [
    'Self',
    'Son',
    'Daughter',
    'Brother',
    'Sister',
    'Relative',
  ];

  static const List<String> religions = [
    'Hindu',
    'Muslim',
    'Christian',
    'Sikh',
    'Jain',
    'Buddhist',
    'Parsi',
    'Inter-Faith',
  ];

  static const List<String> motherTongues = [
    'Tamil',
    'Telugu',
    'Malayalam',
    'Kannada',
    'Hindi',
    'Marathi',
    'Bengali',
    'Gujarati',
    'Punjabi',
    'Urdu',
    'Konkani',
    'Odia',
    'English',
  ];

  static const List<String> maritalStatuses = [
    'Never Married',
    'Divorced',
    'Widowed',
    'Awaiting Divorce',
  ];

  static const List<String> hinduCommunities = [
    'Iyer',
    'Iyengar',
    'Mudaliar',
    'Pillai',
    'Nadar',
    'Gounder',
    'Chettiar',
    'Vanniyar',
    'Reddy',
    'Kamma',
    'Kapu',
    'Nair',
    'Menon',
    'Ezhava',
    'Vokkaliga',
    'Lingayat',
    'Brahmin',
    'Kayastha',
    'Rajput',
    'Agarwal',
    'Maratha',
    'Open to All',
  ];

  static const List<String> rasis = [
    'Mesham (Aries)',
    'Rishabam (Taurus)',
    'Mithunam (Gemini)',
    'Katakam (Cancer)',
    'Simmam (Leo)',
    'Kanni (Virgo)',
    'Thulam (Libra)',
    'Vrischikam (Scorpio)',
    'Dhanusu (Sagittarius)',
    'Makaram (Capricorn)',
    'Kumbham (Aquarius)',
    'Meenam (Pisces)',
  ];

  static const List<String> nakshatras = [
    'Ashwini',
    'Bharani',
    'Krittika',
    'Rohini',
    'Mrigashira',
    'Thiruvathirai (Ardra)',
    'Punarpoosam',
    'Poosam',
    'Ayilyam',
    'Magham',
    'Pooram',
    'Uthiram',
    'Hastham',
    'Chithirai',
    'Swathi',
    'Visakham',
    'Anusham',
    'Kettai',
    'Moolam',
    'Pooradam',
    'Uthiradam',
    'Thiruvonam',
    'Avittam',
    'Sathayam',
    'Poorattathi',
    'Uthirattathi',
    'Revathi',
  ];

  static const List<String> doshamOptions = [
    'None',
    'Chevvai / Manglik Dosham',
    'Naga / Sarpa Dosham',
    'Rahu / Ketu Dosham',
    'Kalathra Dosham',
    'Don\'t Know',
  ];

  static const List<String> muslimSects = [
    'Sunni',
    'Shia',
    'Sunni - Hanafi',
    'Sunni - Shafi',
    'Bohra',
    'Khoja',
    'Pathan',
    'Syed',
    'Other',
  ];

  static const List<String> muslimPracticeLevels = [
    'Very Practicing',
    'Moderate',
    'Spiritual',
    'Cultural',
  ];

  static const List<String> christianDenominations = [
    'Roman Catholic',
    'CSI (Church of South India)',
    'Syrian Christian',
    'Syro-Malabar',
    'Mar Thoma',
    'Jacobite / Orthodox',
    'Pentecostal',
    'Baptist',
    'Methodist',
    'Latin Catholic',
  ];

  static const List<String> sikhCommunities = [
    'Jat Sikh',
    'Khatri',
    'Arora',
    'Ramgarhia',
    'Gursikh',
    'Saini',
    'Open to All',
  ];

  static const List<String> jainSects = [
    'Digambar',
    'Shwetambar - Murtipujak',
    'Shwetambar - Sthanakvasi',
    'Shwetambar - Terapanthi',
  ];

  static const List<String> qualifications = [
    'B.E / B.Tech',
    'M.E / M.Tech',
    'MBBS',
    'MD / MS',
    'BDS / MDS',
    'MBA / PGDM',
    'CA / CPA',
    'M.S (Abroad)',
    'MCA / M.Sc IT',
    'B.Com / M.Com',
    'LLB / LLM',
    'Ph.D / Doctorate',
    'B.Arch / M.Arch',
    'B.Sc / M.Sc',
    'B.A / M.A',
  ];

  static const List<String> employedInOptions = [
    'Private Sector',
    'Government / PSU',
    'Business / Self-Employed',
    'Defence / Civil Services',
    'Healthcare / Hospital',
    'Academia / Research',
    'Not Working Currently',
  ];

  static const List<String> annualIncomes = [
    '₹5L - ₹8L',
    '₹8L - ₹12L',
    '₹12L - ₹15L',
    '₹15L - ₹20L',
    '₹20L - ₹30L',
    '₹30L - ₹50L',
    '₹50L+',
    'Prefer not to disclose',
  ];

  static const List<String> cities = [
    'Chennai',
    'Coimbatore',
    'Madurai',
    'Trichy',
    'Bengaluru',
    'Mysuru',
    'Hyderabad',
    'Visakhapatnam',
    'Kochi',
    'Thiruvananthapuram',
    'Kozhikode',
    'Mumbai',
    'Pune',
    'Delhi NCR',
    'Ahmedabad',
    'Jaipur',
    'Kolkata',
    'Chandigarh',
    'Lucknow',
    'Singapore',
    'Dubai',
    'London',
    'San Jose / Bay Area',
  ];

  static const List<String> diets = [
    'Vegetarian',
    'Eggetarian',
    'Non-Vegetarian',
    'Strict Jain Veg',
    'Halal Non-Veg',
    'Vegan',
  ];

  static const List<String> familyTypes = ['Joint Family', 'Nuclear', 'Extended Joint'];
  static const List<String> familyValues = ['Orthodox', 'Traditional', 'Moderate', 'Liberal'];
  static const List<String> familyStatuses = [
    'Middle Class',
    'Upper Middle Class',
    'Affluent',
    'Traditional Aristocratic',
  ];

  static String formatHeight(int cm) {
    final totalInches = (cm / 2.54).round();
    final feet = totalInches ~/ 12;
    final inches = totalInches % 12;
    return "$feet' $inches\" ($cm cm)";
  }
}
