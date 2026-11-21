# Взаимное рецензирование кода

Рецензент — Линьков М. В., ИКБО-31-24. Проверил работу Бурцева Михаила Андреевича, ИКБО-31-24. [Репозиторий](https://github.com/Misha-Burtsev/rescue-simulator) · [Проверенный коммит 64f5620](https://github.com/Misha-Burtsev/rescue-simulator/commit/64f562000172a98fbe57120213fd3974f50a64e2)

Собрал Java по README на Temurin 21.0.13.1. Оба примера из инструкции и штатный `RegressionTest` прошли. Сверил с Python 3.12.16 маршруты и задымление в двух штатных сценариях, оценки, нарушения и записи в обоих CSV после перезапуска. Результаты совпали. UML соответствует коду. `SmokeRule` и `AirRule` наследуют `ThresholdRule` и вызываются через `List<SafetyRule>`. Граф, данные и очередь маршрутизации используют стандартные коллекции. Код меню, расчётов и хранения находится в отдельных классах.

## Замечания

### [Issue № 1 – При сохранении прогона склеиваются записи CSV](https://github.com/Misha-Burtsev/rescue-simulator/issues/1)

На копии данных сохранил прогон, удалил последний перевод строки в [runs.csv](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/data/runs.csv#L1), перезапустил программу и сохранил второй прогон. Ожидал две записи в журнале. Программа сообщила об успешном сохранении, но склеила записи. При следующем запуске программа вывела ошибку `Неверное число столбцов: runs.csv`.

Предлагаю перед записью добавлять перевод строки, если непустой CSV им не заканчивается. Проверку стоит применить к журналам прогонов и нарушений. [CsvStore.java, строки 85–89](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/rescue/io/CsvStore.java#L85-L89)

### [Issue № 2 – Эталонный маршрут начинается в задымлённом помещении](https://github.com/Misha-Burtsev/rescue-simulator/issues/2)

В копии [scenarios.csv](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/data/scenarios.csv#L2) изменил `fire_room_id` сценария 1 с `3` на `1`. Пункт меню 2 показал блокировку входного тамбура с 0 с. В пункте 3 ожидал сообщение об отсутствии маршрута. Версии на Java и Python построили маршрут на 98 с, а прогон по нему сохранился с оценкой 5 без нарушений.

Предлагаю перед добавлением входного помещения в очередь проверить, доступно ли оно на нулевой секунде. Если вход заблокирован, вернуть отсутствие маршрута. [Scenario.java, строки 54–74](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/rescue/model/Scenario.java#L54-L74) · [routing.py, строки 4–22](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/routing.py#L4-L22)

### [Issue № 3 – Оценка прогона зависит от порядка проходов в CSV](https://github.com/Misha-Burtsev/rescue-simulator/issues/3)

Добавил `14,1,2,40` сразу после заголовка [passages.csv](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/data/passages.csv#L1-L2), оставив штатный проход между комнатами 1 и 2 на 15 с. Для сценария 1 ввёл эталонный маршрут `1 2 5 6 8 9` и ожидал 98 с. Прогон занял 123 с и получил 4. Перенёс ту же строку в конец файла – получил 98 с и оценку 5.

Предлагаю при проверке прогона брать минимальное время среди проходов между двумя комнатами, как при расчёте эталона. Сейчас проверка берёт первый подходящий проход. [TrainingGraph.java, строки 31–35](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/rescue/model/TrainingGraph.java#L31-L35) · [Scenario.java, строки 70–78](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/java/rescue/model/Scenario.java#L70-L78) · [grading.py, строки 10–14](https://github.com/Misha-Burtsev/rescue-simulator/blob/64f562000172a98fbe57120213fd3974f50a64e2/src/grading.py#L10-L14)

## Замечания к моей программе

Рецензент — Бурцев М. А., ИКБО-31-24. Он сверил UML с кодом, проверил наследование, интерфейс, коллекции и читаемость, запустил программу по README на JDK 21. Проверки прошли, результаты Python и Java на демонстрационных данных совпали. [Репозиторий](https://github.com/waitefy/retail-ar-practice) · [Проверенный коммит 21d1aa5](https://github.com/waitefy/retail-ar-practice/commit/21d1aa52e181fbfdc0ece60932e67e1c12950ddc)

### [Issue № 2 – Тест маски принимает координаты, записанные строками](https://github.com/waitefy/retail-ar-practice/issues/2)

В копии `mask_example.json` записал координаты в кавычках. `MaskChecks` прошёл, а `Main` вернул `invalid_contour`. Тест читает координаты через `getAsString()`, поэтому принимает и числа, и строки.

Предлагаю проверять тип координаты перед преобразованием и добавить проверку, что строковая координата отклоняется. [MaskChecks.java, строки 30–45](https://github.com/waitefy/retail-ar-practice/blob/21d1aa52e181fbfdc0ece60932e67e1c12950ddc/src/java/tests/retailar/MaskChecks.java#L30-L45)

Исправил проверку типа координаты в `MaskChecks` и добавил случай со строкой в `PreviewChecks`. Числовой контур прошёл проверку, а копия с координатой `"2"` отклонена. CLI вернул `invalid_contour`. Все 20 групп Java-проверок прошли. [Коммит f5abd10](https://github.com/waitefy/retail-ar-practice/commit/f5abd106f733f63ae6861c04d3433f74c8941c7f)

### [Issue № 3 – `--select` не находит изображение в отдельной копии проекта](https://github.com/waitefy/retail-ar-practice/issues/3)

Проверил запуск с обоими JSON в `src/java/data/`. Если указать `--catalog src/java/data/catalog.json` и `--select` без `--input`, программа ищет изображение в `src/data/` и возвращает `invalid_input`. С явным путём к изображению выбор проходит.

Предлагаю согласовать путь по умолчанию со структурой отдельной копии и проверить запуск с `--select` без `--input`. [Main.java, строки 36–51](https://github.com/waitefy/retail-ar-practice/blob/21d1aa52e181fbfdc0ece60932e67e1c12950ddc/src/java/retailar/Main.java#L36-L51)

Программа ищет `mask_example.json` рядом с указанным каталогом товаров. Из распакованного тестового ZIP запуск с `--catalog src/java/data/catalog.json --variant V002 --select` вернул `selected`. Отдельно проверил, что явный `--input` имеет приоритет. [Коммит 3dab60a](https://github.com/waitefy/retail-ar-practice/commit/3dab60a9c06c45739d1beff96c574c8729800cdd)

### [Issue № 4 – Сверка Python и Java считает `3.0` и `3` разными значениями массы](https://github.com/waitefy/retail-ar-practice/issues/4)

В копии каталога задал массу V001 как `3e0`. Python вернул `3.0`, Java – `3`. Скрипт сообщил о расхождении, потому что сравнивает текст JSON, хотя числовое значение одинаковое.

Предлагаю сравнивать разобранные данные и проверять массу по числовому значению. [compare_versions.py, строки 47–63](https://github.com/waitefy/retail-ar-practice/blob/21d1aa52e181fbfdc0ece60932e67e1c12950ddc/src/compare_versions.py#L47-L63)

Скрипт сравнивает `net_weight_g` по числовому значению. Сверка прошла на штатном каталоге и на копии, где масса V001 записана как `3e0`. Отдельно проверил, что значения `3` и `3.1` дают расхождение. [Коммит 559d8dd](https://github.com/waitefy/retail-ar-practice/commit/559d8dd868f3e9417ebf90ff72646fbac2355f7e)
