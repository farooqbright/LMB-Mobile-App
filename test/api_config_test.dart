import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/core/constants/api_config.dart';
import 'package:lmssystem/models/login_credentials.dart';

void main() {
  test('subdomain uses the root domain default from ApiConfig', () {
    expect(
      ApiConfig.schoolDomain(hostType: SchoolHostType.subdomain, host: 'sls'),
      'sls.myskoolix.com',
    );
  });

  test('subdomain field keeps a custom school domain', () {
    expect(
      ApiConfig.schoolDomain(
        hostType: SchoolHostType.subdomain,
        host: 'sciencelyceum.edu.pk',
      ),
      'sciencelyceum.edu.pk',
    );
  });

  test('domain keeps the full host', () {
    expect(
      ApiConfig.schoolDomain(
        hostType: SchoolHostType.domain,
        host: 'sls.198.211.105.64.nip.io',
      ),
      'sls.198.211.105.64.nip.io',
    );
  });
}
