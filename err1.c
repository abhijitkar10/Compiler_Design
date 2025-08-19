// Tests for unrecognized characters.

int main() {
    int a = 10;
    // The following line has invalid characters: @ and $
    int value@ = a $ 5;
    return 0;
}