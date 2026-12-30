- **D-EDITING-CHARACTER-BARE — the character of PICTURE EDITING is written without quotation marks.** The format of the
  COBOL-2023 phrase is `EDITING character-1 IS literal-1`, and §2023:13.18.40.3 SR8 makes character-1 a letter; examples in
  Annex D of the standard write that letter as a literal, in quotation marks. Wise Owl COBOL follows the format: `PIC 99T99
  EDITING T IS ":"`. A quoted character is refused with a message that says how to write it (COBOL2149). The annex is
  informative, and one spelling keeps the source portable.
  <!--maintainers: Pinned by `conformance:cases/13.18.40-PICTURE/pb568-editing-char1-quoted`. -->
