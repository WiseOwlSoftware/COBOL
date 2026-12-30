- **D-MESSAGE-TAG-BY-VALUE — a message-tag may be passed BY VALUE to a method, and is copied as by SET.** COBOL-2023 lets a
  formal parameter BY VALUE be a message-tag (§2023:14.2.2 SR2), and so the argument of an INVOKE (§2023:14.9.23.3 SR15). The
  conformance rule for such a parameter is that of a MOVE (§2023:14.8.2.3.3), and a MOVE does not take a message-tag, so no
  argument could ever conform. Wise Owl COBOL accepts the INVOKE and gives the method a copy of the tag, as a SET statement
  would; the method cannot change the caller's tag. The CALL statement has its own list for BY VALUE, without message-tag
  (§2023:14.9.4.3 SR22), and there it is refused (COBOL1628): pass the tag BY REFERENCE or BY CONTENT.
  <!--maintainers: Pinned by `conformance:cases/14.9.23-INVOKE/message-tag-invoke-by-value` and
  `conformance:cases/14.9.4-CALL/message-tag-refused-call-by-value`. -->
