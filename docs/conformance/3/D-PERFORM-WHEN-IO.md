- **D-PERFORM-WHEN-IO — `WHEN EXCEPTION IO` in the format of the exception-checking PERFORM (§2023:14.9.28.2 Format 3, a typesetting slip of the
  standard)**: the printed format (page 682) underlines `IO` as one of the four open modes. An underlined word is a keyword, and `IO` is neither in
  the reserved words (§2023:8.9) nor in the context-sensitive words (§2023:8.10); the OPEN and USE statements, whose modes these are, print
  `I-O`. **The word is `I-O`.** `WHEN EXCEPTION IO` is the file-name alternative of the same braces: it names the file IO of a program that
  has one, and is refused where no file has that name.
