#include "database.hpp"
#include "queries.hpp"
#include <iostream>

int main() {
    Database db;

    if (!db.connect()) {
        return 1;
    }

    if (!db.createTables()) {
        return 1;
    }

    if (!db.insertSampleData()) {
        return 1;
    }

    executeQueries(db.getConnection());

    db.disconnect();
    std::cout << "\n🏁 Работа завершена.\n";
    return 0;
}