*** Settings ***
Library    Browser
Resource    ${CURDIR}${/}..${/}resources${/}common_keywords.robot

Suite Setup    Open Todo Application
Suite Teardown    Close Browser

*** Test Cases ***
Добавление новой задачи
    [Documentation]    Проверяем что можно добавить новую задачу
    [Tags]    add    smoke
    Add New Task    Изучить Robot Framework
    Task Should Be Visible    Изучить Robot Framework
    ${count}=    Get Task Count
    Should Be Equal    ${count}    1

Добавление нескольких задач
    [Documentation]    Проверяем добавление нескольких задач
    [Tags]    add
    Add New Task    Написать первый тест
    Add New Task    Изучить Playwright
    Add New Task    Запустить все тесты
    
    Task Should Be Visible    Написать первый тест
    Task Should Be Visible    Изучить Playwright
    Task Should Be Visible    Запустить все тесты
    
    ${count}=    Get Task Count
    Should Be Equal    ${count}    4

Отметка задачи как выполненной
    [Documentation]    Проверяем работу чекбоксов
    [Tags]    complete
    Add New Task    Протестировать чекбокс
    Complete Task    Протестировать чекбокс
    
    # Проверяем что задача помечена как выполненная
    Get Element    css=.task-item:has-text("Протестировать чекбокс").completed
    ${completed_count}=    Get Text    id=completedTasks
    Should Contain    ${completed_count}    1

Удаление задачи
    [Documentation]    Проверяем удаление задач
    [Tags]    delete
    Add New Task    Задача для удаления
    ${count_before}=    Get Task Count
    Delete Task    Задача для удаления
    Sleep    500ms    # Даем время на анимацию
    ${count_after}=    Get Task Count
    Should Be Equal    ${count_after}    ${count_before - 1}

Фильтрация задач
    [Documentation]    Проверяем работу фильтров
    [Tags]    filter
    # Добавляем задачи
    Add New Task    Активная задача 1
    Add New Task    Активная задача 2
    Add New Task    Выполненная задача
    Complete Task    Выполненная задача
    
    # Проверяем фильтр "Активные"
    Click    css=.filter-btn[data-filter="active"]
    Task Should Be Visible    Активная задача 1
    Task Should Be Visible    Активная задача 2
    Task Should Not Be Visible    Выполненная задача
    
    # Проверяем фильтр "Выполненные"
    Click    css=.filter-btn[data-filter="completed"]
    Task Should Not Be Visible    Активная задача 1
    Task Should Not Be Visible    Активная задача 2
    Task Should Be Visible    Выполненная задача
    
    # Возвращаемся к "Все"
    Click    css=.filter-btn[data-filter="all"]
    Task Should Be Visible    Активная задача 1
    Task Should Be Visible    Активная задача 2
    Task Should Be Visible    Выполненная задача

Валидация пустого ввода
    [Documentation]    Проверяем что нельзя добавить пустую задачу
    [Tags]    validation
    # Кнопка должна быть disabled при пустом поле
    Get Element States    button#addButton    contains    disabled
    
    # Вводим пробелы - кнопка должна остаться disabled
    Fill Text    input#taskInput    ${SPACE * 5}
    Get Element States    button#addButton    contains    disabled
    
    # Вводим нормальный текст - кнопка становится активной
    Fill Text    input#taskInput    Нормальная задача
    Get Element States    button#addButton    contains    enabled

*** Keywords ***
Clear All Tasks
    [Documentation]    Очищает все задачи (для подготовки тестов)
    # Перезагружаем страницу чтобы сбросить состояние
    Reload
    # Ждем пока приложение загрузится
    Wait For Elements State    h1    visible