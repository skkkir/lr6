#ifndef DATABASE_HPP
#define DATABASE_HPP

#include <pqxx/pqxx>
#include <string>

class Database {
public:
    Database();
    ~Database();

    Database(const Database&) = delete;
    Database& operator=(const Database&) = delete;
    
    bool connect();
    void disconnect();
    bool isConnected() const;
    pqxx::connection& getConnection();

    bool createTables();
    bool insertSampleData();

private:
    pqxx::connection* conn;
    bool connected;
};

#endif