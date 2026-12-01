class CityEscalationContact {
  final String cityName;
  final String agencyName;
  final String email;
  final String portalUrl;
  final String phone;
  final bool emailAcceptsDirect311;

  const CityEscalationContact({
    required this.cityName,
    required this.agencyName,
    required this.email,
    required this.portalUrl,
    required this.phone,
    required this.emailAcceptsDirect311,
  });
}

class CityEscalationContacts {
  CityEscalationContacts._();

  static const Map<String, CityEscalationContact> _byKey = {
    'houston': CityEscalationContact(
      cityName: 'Houston',
      agencyName: 'Houston 311',
      email: '311@houstontx.gov',
      portalUrl: 'https://houston311.powerappsportals.us/en-US/',
      phone: '713-837-0311',
      emailAcceptsDirect311: true,
    ),
    'chicago': CityEscalationContact(
      cityName: 'Chicago',
      agencyName: 'Chicago DOT (CDOT)',
      email: 'CDOTNews@CityofChicago.org',
      portalUrl: 'https://311.chicago.gov',
      phone: '312-744-5000',
      emailAcceptsDirect311: false,
    ),
    'sanfrancisco': CityEscalationContact(
      cityName: 'San Francisco',
      agencyName: 'SF Public Works',
      email: 'dpw@sfdpw.org',
      portalUrl: 'https://sf311.org',
      phone: '311',
      emailAcceptsDirect311: false,
    ),
  };

  static CityEscalationContact forCity(String cityName) {
    final key = cityName.replaceAll(' ', '').toLowerCase();
    return _byKey[key] ??
        CityEscalationContact(
          cityName: cityName,
          agencyName: '$cityName Public Works / 311',
          email: '',
          portalUrl: 'https://www.google.com/search?q=${Uri.encodeComponent('$cityName 311 report')}',
          phone: '311',
          emailAcceptsDirect311: false,
        );
  }
}