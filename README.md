# Bibliotheca

Flutter App designed to handle a personal library with books, authors and categories with a synchronization with an REST API

## Description

Bibliotheca is a mobile app designed to handle a personal library. It allows users to create, read, modify books, authors and categories.

## Technical Architecture

### Local database
- SQLite via `sqflite_common_ffi`
- Tables : `livre`, `auteur`, `categorie`
- Sync fields : `is_synced`, `server_id`

### API REST
- Backend : Spring Boot
- URL de base : `http://10.0.2.2:8080/api` (Android emulator)
- Endpoints :
    - GET/POST/PUT/DELETE `/livres`
    - GET/POST/PUT/DELETE `/auteurs`
    - GET/POST/PUT/DELETE `/categories`

