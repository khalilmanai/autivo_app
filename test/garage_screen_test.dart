import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/network/result.dart';
import 'package:autivo/data/models/car.dart';
import 'package:autivo/data/models/vin_decode.dart';
import 'package:autivo/domain/repositories/car_repository.dart';
import 'package:autivo/domain/usecases/car/car_use_cases.dart';
import 'package:autivo/l10n/translations/strings.g.dart';
import 'package:autivo/presentation/viewmodels/garage_viewmodel.dart';
import 'package:autivo/presentation/views/garage/add_car_screen.dart';
import 'package:autivo/presentation/views/garage/garage_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('garage sliver header lays out with a loaded vehicle', (
    tester,
  ) async {
    final car = _testCar();
    final repository = _FakeCarRepository(car);
    final viewModel = _viewModel(repository);

    await tester.pumpWidget(
      TranslationProvider(
        child: ShadApp(
          theme: buildLightTheme(),
          home: ChangeNotifierProvider.value(
            value: viewModel,
            child: const GarageScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toyota Camry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add car separates steps and retains basic information', (
    tester,
  ) async {
    final viewModel = _viewModel(_FakeCarRepository(_testCar()));
    await tester.pumpWidget(
      TranslationProvider(
        child: ShadApp(
          theme: buildLightTheme(),
          home: ChangeNotifierProvider.value(
            value: viewModel,
            child: const AddCarScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Engine'), findsNothing);

    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Engine'), findsNothing);

    await tester.enterText(find.byType(CupertinoTextField).at(0), 'Toyota');
    await tester.enterText(find.byType(CupertinoTextField).at(1), 'Camry');
    await tester.enterText(find.byType(CupertinoTextField).at(2), '2022');
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Technical Details'), findsOneWidget);
    expect(find.text('Engine'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Make'), findsNothing);

    await tester.ensureVisible(find.text('Back'));
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
    expect(
      tester
          .widget<CupertinoTextField>(find.byType(CupertinoTextField).at(0))
          .controller
          ?.text,
      'Toyota',
    );
    expect(tester.takeException(), isNull);
  });
}

Car _testCar() => Car(
  id: 'car-1',
  ownerId: 'owner-1',
  make: 'Toyota',
  model: 'Camry',
  year: 2022,
  fuelType: 'gasoline',
  transmission: 'automatic',
  mileage: 5000,
  color: '',
  colorName: '',
  vin: '',
  licensePlate: 'ABC-123',
  engine: '2.0L',
  status: 'active',
  serviceInterval: 10000,
  identification: const IdentificationData(
    method: 'manual',
    confidence: 'high',
    confirmedByUser: true,
  ),
  createdAt: DateTime(2022),
  updatedAt: DateTime(2022),
);

GarageViewModel _viewModel(ICarRepository repository) => GarageViewModel(
  CreateCarUseCase(repository),
  ListCarsUseCase(repository),
  GetCarUseCase(repository),
  UpdateCarUseCase(repository),
  DeleteCarUseCase(repository),
  DecodeVinUseCase(repository),
  UploadCarImageUseCase(repository),
  DeleteCarImageUseCase(repository),
);

class _FakeCarRepository implements ICarRepository {
  _FakeCarRepository(this.car);

  final Car car;

  @override
  Future<Result<Car>> createCar(CreateCarRequest request) async =>
      Result.success(car);

  @override
  Future<Result<void>> deleteCar(String id) async => Result.success(null);

  @override
  Future<Result<Car>> deleteImage(String carId) async => Result.success(car);

  @override
  Future<Result<VinDecodeResult>> decodeVin(String vin) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<Car>> getCar(String id) async => Result.success(car);

  @override
  Future<Result<List<Car>>> listCars() async => Result.success([car]);

  @override
  Future<Result<Car>> updateCar(String id, UpdateCarRequest request) async =>
      Result.success(car);

  @override
  Future<Result<Car>> uploadImage(String carId, XFile file) async =>
      Result.success(car);
}
