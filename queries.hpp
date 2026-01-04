#ifndef QUERIES_HPP
#define QUERIES_HPP

#include <pqxx/pqxx>
#include <vector>
#include <string>

void executeQueries(pqxx::connection& conn);

#endif