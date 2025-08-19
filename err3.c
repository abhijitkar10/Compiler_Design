// Tests an unterminated string.

int main() {
    // The string below is missing its closing quote.
    const char *my_string = "Hello, world;
    return 0;
}