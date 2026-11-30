workspace "ИС деканата" "Архитектурная модель варианта 4" {

    !impliedRelationships false

    model {

        student = person "Студент" "Просматривает успеваемость"

        employee = person "Сотрудник деканата" "Ведёт учёт студентов и приказов"

        teacher = person "Преподаватель" "Вносит оценки и результаты пересдач"

        dean = person "Декан" "Рассматривает и утверждает приказы"

        admission = softwareSystem "ИС приёмной комиссии" "Предоставляет сведения об абитуриентах" "External"

        sso = softwareSystem "SSO вуза" "Единая аутентификация пользователей" "External"

        deanery = softwareSystem "ИС деканата" "Учёт контингента, приказов, сессий и задолженностей" {

            portal = container "Личный кабинет студента" "Просмотр оценок и задолженностей" "React"

            staff = container "АРМ сотрудников деканата" "Приказы, согласование и аттестация" "React"

            api = container "Backend API" "Бизнес-логика и REST API" "Java / Spring Boot" {

                controller = component "RESTController" "Принимает запросы пользователей" "Spring MVC"

                orders = component "OrderService" "Оформление и согласование приказов" "Java"

                registry = component "RegistryService" "Учёт студентов, факультетов и групп" "Java"

                attestation = component "AttestationService" "Оценки, сессии и задолженности" "Java"

                admissionGateway = component "AdmissionGateway" "Интеграция с приёмной комиссией" "Java"

                authGateway = component "AuthGateway" "Аутентификация и контроль доступа" "Spring Security"

                repositories = component "Repositories" "Хранение доменных объектов" "Spring Data JPA"

                jobs = component "JobService" "Обработка таймаутов и событий" "Java"
            }

            db = container "Основная БД" "Студенты, группы, приказы, оценки и события" "PostgreSQL" "Database"

            worker = container "Фоновый обработчик" "Таймауты согласования и доставка уведомлений" "Java / Spring Boot"
        }

        student -> deanery "Просматривает успеваемость" "HTTPS"
        employee -> deanery "Оформляет приказы и ведёт учёт" "HTTPS"
        teacher -> deanery "Вносит результаты аттестации" "HTTPS"
        dean -> deanery "Согласовывает приказы" "HTTPS"

        deanery -> admission "Получает сведения об абитуриентах" "JSON/HTTPS"
        deanery -> sso "Аутентифицирует пользователей" "OIDC/HTTPS"

        student -> portal "Просматривает успеваемость" "HTTPS"
        employee -> staff "Оформляет приказы и ведёт учёт" "HTTPS"
        teacher -> staff "Вносит результаты аттестации" "HTTPS"
        dean -> staff "Согласовывает приказы" "HTTPS"

        portal -> api "Запрашивает данные" "JSON/HTTPS"
        staff -> api "Выполняет операции" "JSON/HTTPS"

        api -> db "Читает и сохраняет данные" "JDBC/SQL"
        api -> admission "Получает сведения об абитуриентах" "JSON/HTTPS"
        api -> sso "Аутентифицирует пользователей" "OIDC/HTTPS"

        worker -> api "Обрабатывает таймауты и события" "JSON/HTTPS"

        portal -> controller "Запрашивает успеваемость" "JSON/HTTPS"
        staff -> controller "Выполняет операции" "JSON/HTTPS"
        worker -> jobs "Запускает фоновые задачи" "JSON/HTTPS"

        controller -> authGateway "Проверяет доступ"
        controller -> orders "Управляет приказами"
        controller -> registry "Получает сведения о студентах"
        controller -> attestation "Управляет аттестацией"

        orders -> registry "Проверяет и регистрирует студентов"
        orders -> admissionGateway "Запрашивает сведения"
        orders -> repositories "Сохраняет приказы и события"

        registry -> repositories "Работает с контингентом"
        attestation -> registry "Проверяет статус студента"
        attestation -> repositories "Сохраняет оценки и долги"

        jobs -> orders "Отменяет просроченные приказы"
        jobs -> repositories "Обрабатывает события"

        repositories -> db "Читает и сохраняет данные" "JDBC/SQL"

        admissionGateway -> admission "Получает сведения" "JSON/HTTPS"

        authGateway -> sso "Проверяет учётную запись" "OIDC/HTTPS"
    }

    views {

        systemContext deanery "Context" {
            include *
            autolayout tb
        }

        container deanery "Containers" {
            include *
            autolayout tb
        }

        component api "Components" {
            include *
            autolayout tb
        }

        styles {
            element "Database" {
                shape Cylinder
            }
        }
    }
}