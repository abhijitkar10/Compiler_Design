// Tests an unterminated multi-line comment.

int main() {
    printf("This code is fine.");
}

/* This is a comment that is never closed.
   The lexer should detect this when it reaches the end of the file.