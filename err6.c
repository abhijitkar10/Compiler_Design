// Tests an invalid character literal.

int main() {
    char initial = 'ab'; // Too many characters.
    char unclosed = 'c;   // Not closed.
    return 0;
}