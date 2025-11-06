*** Settings ***
Library           Browser
Library           BuiltIn

*** Variables ***
${TODO PAGE URL}  file:///${CURDIR}${/}..${/}pages${/}todo_page.html
${BROWSER}          chromium
${HEADLESS}         False

*** Keywords ***
Open Todo Application
    [Documentation]    Открывает приложение Todo в браузере
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Page    ${TODO PAGE URL}
    Wait For Elements State    h1    visible
    ${title}=    Get Text    h1
    Should Contain    ${title}    Мой Список Задач

Add New Task
    [Documentation]    Добавляет новую задачу
    [Arguments]    ${task_text}
    Fill Text    input#taskInput    ${task_text}
    Click    button#addButton
    Wait For Elements State    css=.task-item >> text="${task_text}"    visible

Get Task Count
    [Documentation]    Возвращает количество задач в статистике
    ${count_text}=    Get Text    id=totalTasks
    ${count}=    Evaluate    re.search(r'\\d+', '${count_text}').group()    modules=re
    RETURN    ${count}

Task Should Be Visible
    [Documentation]    Проверяет что задача отображается
    [Arguments]    ${task_text}
    Get Element    css=.task-item >> text="${task_text}"

Task Should Not Be Visible
    [Documentation]    Проверяет что задача НЕ отображается
    [Arguments]    ${task_text}
    Wait For Elements State    css=.task-item >> text="${task_text}"    hidden

Complete Task
    [Arguments]    ${task_text}
    Click    css=.task-item:has-text("${task_text}") .task-checkbox

Delete Task
    [Arguments]    ${task_text}
    Click    css=.task-item:has-text("${task_text}") .delete-btn