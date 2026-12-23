-- Начальная инициализация PostgreSQL (выполняется образом postgres
-- только при первом запуске с пустым томом postgres-data).
--
-- Имена БД должны совпадать с переменными *_DB_NAME в .env.

-- Общая онтологическая БД (AT-ONTOLOGY и все компоненты F_s/F_q/F_k/F_kr/F_am)
CREATE DATABASE at_ontology;

-- Служебная БД F_s (AT_ONTOLOGY_STRUCTURE); она же structure-БД для остальных
-- компонентов (настройки совместимости моделей онтологий)
CREATE DATABASE at_ontology_structure;

-- Служебные БД компонентов
CREATE DATABASE at_ontology_questions;
CREATE DATABASE at_ontology_competencies;
CREATE DATABASE at_ontology_competence_links;
CREATE DATABASE at_ontology_repertory_grids;

-- БД сервиса пользователей и авторизации (AT_USER_NG / AuthWorker)
CREATE DATABASE at_user_ng;
