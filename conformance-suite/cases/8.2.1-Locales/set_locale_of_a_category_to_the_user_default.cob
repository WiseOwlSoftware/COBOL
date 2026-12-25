*>--- conformance-case
*> id: set_locale_of_a_category_to_the_user_default
*> rules: [GR-8.2.1-p6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of GR-8_2_1-p9: SET LOCALE names a category in the place where that program writes SYSTEM-DEFAULT.
IDENTIFICATION DIVISION.
PROGRAM-ID. D821C.
PROCEDURE DIVISION.
M.
    SET LOCALE LC_ALL TO USER-DEFAULT.
    DISPLAY "SET".
    STOP RUN.
