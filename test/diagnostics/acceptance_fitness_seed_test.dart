import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/diagnostics/application/acceptance_data_providers.dart';
import 'package:sesame_notes/domain/fitness/fitness_rules.dart';
import 'package:sesame_notes/providers/default_book_provisioner.dart';
import 'package:sesame_notes/shared/providers/database_providers.dart';
import 'package:sesame_notes/shared/providers/default_book_actions_provider.dart';
import 'package:sesame_notes/shared/providers/fitness_repository_provider.dart';
import 'package:sesame_notes/shared/providers/fitness_space_provider.dart';

/// 验收数据动作依赖真实仓储、默认本装配与本地偏好，这里只替换存储。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SesameDatabase db;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        defaultBookProvisionerProvider.overrideWith(DefaultBookProvisioner.new),
      ],
    );
    // 先释放依赖数据库的容器订阅（addTearDown 后注册先执行），再关闭数据库。
    addTearDown(db.close);
    addTearDown(container.dispose);
  });

  test('没有健身空间时一键填充会先补建默认空间并写入场景数据', () async {
    // 全新安装：目录为空，当前空间选择为空。
    expect(await container.read(currentFitnessSpaceIdProvider.future), isNull);

    await container.read(acceptanceDataActionsProvider).seedAcceptanceFitness();

    final spaceId = await container.read(currentFitnessSpaceIdProvider.future);
    expect(spaceId, isNotNull);

    final repository = container.read(fitnessQueryRepositoryProvider);
    final workouts = await repository.getWorkouts();
    // 进行中、已完成、未开始三类训练都要生成，才能覆盖验收场景。
    expect(workouts, isNotEmpty);
    expect(
      workouts.where((workout) => workout.status == 'in_progress'),
      hasLength(1),
    );
    expect(workouts.any((workout) => workout.status == 'completed'), isTrue);
    expect(await repository.getTemplates(), isNotEmpty);
    expect(await repository.getPlans(), isNotEmpty);
  });

  test('已有健身空间时一键填充沿用当前空间', () async {
    // 预先建好并选中一个本机空间，模拟用户已有数据。
    final spaces = container.read(fitnessSpaceRepositoryProvider);
    final existing = await spaces.createBook(
      id: const Uuid().v4(),
      name: '已有空间',
    );
    await container
        .read(currentFitnessSpaceIdProvider.notifier)
        .select(existing.id);

    await container.read(acceptanceDataActionsProvider).seedAcceptanceFitness();

    expect(
      await container.read(currentFitnessSpaceIdProvider.future),
      existing.id,
    );
    final repository = container.read(fitnessQueryRepositoryProvider);
    expect(await repository.getWorkouts(), isNotEmpty);
    // 不会因为填充再建出第二个空间。
    expect(await container.read(fitnessSpacesProvider.future), hasLength(1));
  });

  test('已有进行中训练时给出专属错误，不写入半批数据', () async {
    final actions = container.read(acceptanceDataActionsProvider);
    await actions.seedAcceptanceFitness();

    // 首轮填充会留下一个进行中训练，此时再次填充应明确拒绝。
    await expectLater(
      actions.seedAcceptanceFitness(),
      throwsA(isA<FitnessRunningWorkoutException>()),
    );
  });
}
