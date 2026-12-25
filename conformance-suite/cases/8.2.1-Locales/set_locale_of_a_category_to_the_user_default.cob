*>--- conformance-case
*> id: set_locale_of_a_category_to_the_user_default
*> rules: [GR-8.2.1-p6, SR-14.9.39.3-25, 2014-SR-14.9.35.2-25,
*>    2002-SR-14.8.35.2-24]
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
