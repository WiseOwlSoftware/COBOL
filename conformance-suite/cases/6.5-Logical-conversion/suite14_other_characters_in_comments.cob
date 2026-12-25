*>--- conformance-case
*> id: suite14_other_characters_in_comments
*> rules: [GR-6.5-9, SR-6.4.4.1-p2, SR-8.1.2-p3,
*>    2014-SR-6.4.3-p2, 2014-GR-6.5-9]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> A comment and an alphanumeric literal may contain characters
      *> that are not in the COBOL character repertoire (§2014:6.4.3,
      *> §2023:6.4.4.1, §2023:8.1.2). The comments below hold such
      *> characters and a DISPLAY statement; none of it is compiled, and
      *> the lines after them are read one by one to the end (§2023:6.5
      *> GR9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OCHC.
       PROCEDURE DIVISION.
       MAIN-P.
           *> ~ ` ! ^ { } | \ ? % DISPLAY "HIDDEN".
           DISPLAY "FIRST". *> ~!^ DISPLAY "HIDDEN".
           DISPLAY "[~!^|?%]".
           DISPLAY "LAST".
           STOP RUN.
