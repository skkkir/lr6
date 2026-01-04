# Makefile для Mac M1/M2/M3 (Apple Silicon)

CXX = g++
CXXFLAGS = -std=c++17 -Wall -I/opt/homebrew/include -I/opt/homebrew/opt/libpq/include

# Для Homebrew на Apple Silicon
PQXX_LIBS = -L/opt/homebrew/lib -lpqxx
LIBPQ_PATH = -L/opt/homebrew/opt/libpq/lib -lpq

LDFLAGS = $(PQXX_LIBS) $(LIBPQ_PATH)

TARGET = tech_store_app
SRCS = main.cpp database.cpp queries.cpp
OBJS = $(SRCS:.cpp=.o)

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CXX) $(OBJS) -o $(TARGET) $(LDFLAGS)

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(TARGET)

run: $(TARGET)
	./$(TARGET)

# Проверка установки зависимостей
check-deps:
	@echo "Проверка установленных зависимостей..."
	@if [ -d "/opt/homebrew/include/pqxx" ]; then \
		echo "✓ libpqxx найдена в /opt/homebrew/include/pqxx"; \
	else \
		echo "✗ libpqxx не найдена. Установите: brew install libpqxx"; \
	fi
	@if [ -d "/opt/homebrew/opt/libpq/include" ]; then \
		echo "✓ PostgreSQL libpq найдена"; \
	else \
		echo "✗ libpq не найдена. Установите: brew install libpq"; \
	fi

# Установка зависимостей
install-deps:
	brew update
	brew install libpqxx
	brew install libpq

.PHONY: all clean run check-deps install-deps