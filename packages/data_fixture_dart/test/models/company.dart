import 'package:data_fixture_dart/data_fixture_dart.dart';

import 'person.dart';

class Company {
  final int id;
  final String name;
  final List<Person> employees;

  Company({
    required this.id,
    required this.name,
    required this.employees,
  });
}

extension CompanyFixture on Company {
  static JsonFixtureFactory<Company> factory() => _CompanyFixtureFactory();
}

class _CompanyFixtureFactory extends JsonFixtureFactory<Company> {
  @override
  FixtureDefinition<Company> definition() => define.indexed(
        (faker, index) => Company(
          id: index,
          name: faker.company.name(),
          employees: PersonFixture.factory().makeMany(5),
        ),
      );

  @override
  JsonFixtureDefinition<Company> jsonDefinition() => defineJson(
        (company, [int index = 0]) => {
          "id": index,
          "name": company.name,
          "employees":
              PersonFixture.factory().makeJsonArrayFromMany(company.employees),
        },
      );
}

extension CompanyTraits on JsonFixtureFactory<Company> {
  JsonFixtureFactory<Company> empty() => redefine(
        (company) => Company(id: company.id, name: company.name, employees: []),
      );
}
