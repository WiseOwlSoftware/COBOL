# Contradictions in the draft of the next COBOL standard

Draft: ISO/IEC CD 1.3 1989:202x, dated 2026-05-13. Page numbers are pages of the PDF file. The descriptions are in our own words.

Claude, Anthropic's AI model, read the whole draft and a second set of agents tried to overturn each finding; these 221 held up. Some may still be wrong: please open an issue if you find one. Plain typing errors and wrong rule numbers are not listed.

**Serious** means that two careful implementors could build compilers that behave differently, or that valid source becomes invalid or the reverse.

**Origin** says whether the 2023 standard already has the contradiction. "The 2023 text was changed here" means that the draft reworded one of the places; whether 2023 has the same conflict is not decided.

## Serious (81)

### 1. The hyphen in column 7 is no longer in the list of fixed indicators

The list of fixed indicators has the asterisk, the slant and the space only. Other rules still tell how a line with a fixed continuation indicator continues the line before it, and the logical conversion still processes it. The draft uses an indicator that it no longer defines, and does not say which character it is.

- One place: 6.2.2, page 65
- The other: 6.3.4, 6.3.5, page 68; 6.5 rule 6, page 71
- Origin: new in this draft

### 2. The floating literal continuation indicator is used but no longer defined

The list of floating indicators has only the comment and the directive indicator. Syntax rules, the rules for free-form continuation and the logical conversion all use a floating literal continuation indicator, and one of them says that it is defined in that list. The draft never states what the programmer has to write.

- One place: 6.2.3.1, page 65
- The other: 6.2.3.2 SR2 b), SR4, SR5, page 66; 6.4.2, page 70; 6.5 rule 4, page 71
- Origin: new in this draft

### 3. The macro concatenation operator is spelled #& and #+

The general format and the list of special character words write the operator that joins two macro words as #&. The general rule for it and the worked example write #+. A program that follows the example is rejected by a compiler that follows the format, and the reverse.

- One place: 7.2.5.2 format 4, page 85; 8.3.2.4.2, page 145
- The other: 7.2.5.4 GR4, page 86; D.38.6, page 1279
- Origin: new in this draft

### 4. A macro that invokes itself: endless expansion or left as it is

The rules say that every macro invocation in a macro's text is processed again by the same procedure, with no exception. The annex says that a macro that invokes itself, directly or through another macro, is not expanded again and stays in the text. By the rules the annex example never ends.

- One place: 7.2.6.4 GR4, GR4 d) 2, GR5, page 87-88
- The other: D.38.3, page 1277-1278
- Origin: new in this draft

### 5. COBOL-WORDS LOCAL: applies to the next program, or to the first one

A syntax rule lets a LOCAL directive stand before any compilation unit and applies it to the unit that follows. A general rule says that with LOCAL the earlier directive is used in all units other than the first one, and the annex says that LOCAL applies only to the first unit. For a LOCAL directive before the third program the texts give opposite results.

- One place: 7.3.10.3 SR2, page 95
- The other: 7.3.10.4 GR8, page 99; D.12.1, page 1164
- Origin: new in this draft

### 6. COBOL-WORDS SUBSTITUTE of a word named before: error or override

One rule says that the word replaced by SUBSTITUTE shall not match a word named in an earlier COBOL-WORDS directive. Another rule names the same operand among those where a repeated word is allowed and the newest directive applies. The same source is an error by the first and valid by the second.

- One place: 7.3.10.3 SR6 d), page 96
- The other: 7.3.10.4 GR8, page 99
- Origin: new in this draft

### 7. COBOL-WORDS lists some functions as new in two different standards

To switch off the functions that a given standard added, the draft lists them per standard. EXCEPTION-FILE and EXCEPTION-FILE-N are listed as added in 2002 and again in 2023, and UPPER-CASE in 1985 and again in 2014. A function can be added only once, so the lists do not match what they say they are.

- One place: 7.3.10.3 SR7 a), b), page 96-97
- The other: 7.3.10.3 SR7 c), d), page 98
- Origin: new in this draft

### 8. COBOL-WORDS RESET of one function removed by NEW-FUNCTIONS

RESET acts on a word that an earlier directive named in a literal. NEW-FUNCTIONS removes functions without naming them. The annex says that RESET CONVERT after NEW-FUNCTIONS makes CONVERT available again, but by the rules the word matches nothing and RESET has no effect.

- One place: 7.3.10.3 SR6 g), page 96; 7.3.10.4 GR7, page 99
- The other: D.12.3, page 1164; D.12.6, page 1165-1166
- Origin: new in this draft

### 9. TURN inside an exception-checking PERFORM is forbidden, and also given an effect

A rule of the TURN directive says that it shall not be written within an exception-processing PERFORM statement. The rules of that PERFORM say that a TURN in its first group of statements that switches checking off prevents the WHEN phrase from being used. The second rule describes source that the first makes invalid.

- One place: 7.3.26.3 SR5, page 123
- The other: 14.9.31.4 GR14, page 761
- Origin: already in 2023

### 10. ALL with a UTF-8 literal: in the MOVE table, but not allowed by the definition

The definition of the figurative constant ALL literal permits alphanumeric, boolean and national literals only. The MOVE table that gives the category of such a constant has a fourth row with category UTF-8. The table gives a meaning to something that cannot be written.

- One place: 8.3.3.7.3 SR2, page 155
- The other: 14.9.28.4 Table 21, page 741
- Origin: new in this draft

### 11. A figurative constant used with UTF-8 data: alphanumeric or UTF-8

The rules for figurative constants know two cases: national where national characters are required, and alphanumeric everywhere else. The table of the MOVE statement gives the constant the category UTF-8 when the receiver is UTF-8. HIGH-VALUE moved to a UTF-8 item is then either the highest alphanumeric character or something else that no rule defines.

- One place: 8.3.3.7.4 GR1, GR6, GR7, page 156
- The other: 14.9.28.4 Table 21, page 741
- Origin: new in this draft

### 12. Reference modification of UTF-8 items: described in the annex, not permitted by the rule

The rule for reference modification lists the kinds of item that may be reference-modified; an elementary UTF-8 item is not in it. Annex D explains with a worked example how a MOVE to part of a UTF-8 item shifts the characters behind it. The example is invalid by the rule.

- One place: 8.4.3.3.3 SR1, SR2, SR5, page 172
- The other: D.35.6, page 1265
- Origin: new in this draft

### 13. ADDRESS OF FUNCTION with a data item: the rule for matching the name is missing

ADDRESS OF FUNCTION may take a data item that holds the name of the function, and the rule refers to the clause on user-defined words for how the value identifies the function. That clause treats programs and methods and never functions, and its closed list of places for an externalized name leaves this one out. Whether the content is folded like a COBOL word or taken as it stands is not said.

- One place: 8.4.3.13.4 GR1, page 183
- The other: 8.3.2.2, page 138 and 139
- Origin: already in 2023

### 14. SET of a dynamic table beyond its expected capacity: allowed or refused

A dynamic table can have an expected capacity. The clause on the table says that an operation that passes it raises the nonfatal condition EC-BOUND-OVERFLOW and may then continue, so the table grows. The SET statement, the explicit way to change the capacity, says that the operation is unsuccessful and names another condition, EC-BOUND-SET.

- One place: 8.5.1.9.6 item 1, page 201; also 8.5.1.9.1, page 199
- The other: 14.9.42.4 GR33, page 816
- Origin: in 2023 in a different form

### 15. A concatenation of data items may stand wherever a literal may stand

The draft lets the operands of a concatenation be data items, whose content is known only when the program runs, and one rule deals with an operand that is null at that time. Another rule, kept from the edition that had literals only, calls the result equivalent to a literal and allows it anywhere a literal is allowed. That includes places that are fixed at compile time, such as a VALUE clause.

- One place: 8.8.3.4 GR4, page 230
- The other: 8.8.3.2 format and 8.8.3.4 GR1, page 229
- Origin: new in this draft

### 16. Comparing a group that is null: equality has a result, or it is an exception

The comparison rules exempt two groups of the same strong type from the null-data exception, and for a test of equality they say that two null items count as equal. The NULLABLE clause says that a group which is null may be used only in the IS NULL test, in a MOVE between groups of one strong type and in INITIALIZE. Any other reference raises EC-DATA-NULL.

- One place: 8.8.4.2.4 GR1, page 232; 8.8.4.2.13, page 236
- The other: 13.18.38.4 GR3, page 481
- Origin: new in this draft

### 17. Testing a null group with IS NULL raises the null-data exception

The test IS NULL is meant to find an item that is null, and it is one of the few permitted uses of a null group. One rule exempts this test from the null-data exception. The next rule, for groups that hold null items, has no exemption, and when a group is null all its items are null.

- One place: 8.8.4.4.4 GR2, page 240
- The other: 8.8.4.4.4 GR1 and GR5 n), page 240 and 242; 13.18.38.4 GR3, page 481
- Origin: new in this draft

### 18. Words used by compiler directives are missing from the list of directive words

Directives are built from compiler-directive words, and one list says which these are. The list lacks MACRO and END-MACRO, most option words of FLAG-14, and also EVALUATE, END-EVALUATE, LOCAL and RESET, though directives use them and Annex E says that LOCAL and RESET were added. A compilation variable may not have the name of a word in the list, so it matters which words are in it.

- One place: 8.12, page 262; 7.3.3 SR6, page 89; 7.3.11.3 SR1
- The other: 7.3.13, 7.3.14.2, 7.3.10.2 and the MACRO directive; E.2 item 4, page 1282
- Origin: in 2023 in a different form

### 19. Does COMMIT release the file lock of a file that is still open

For files under commit control, two texts say that COMMIT releases all file locks. Two others say that COMMIT releases the file lock of a file that has been closed. The lock set by OPEN is what keeps other run units out until the file is closed, so releasing it while the file is open defeats SHARING WITH NO OTHER.

- One place: 9.1.19.3, page 281; 14.9.7.4 GR3, page 660
- The other: 9.1.15, item 1 and last paragraph, page 279; 14.9.7.4 GR4, page 660
- Origin: new in this draft

### 20. File locks after ROLLBACK: all released, some released, or put back

Three texts treat the file locks at a ROLLBACK. One releases all of them. One releases only those of files opened since the last commit. The ROLLBACK statement itself puts all locks back to what they were at the last COMMIT, which keeps the lock of a file that was open then.

- One place: 9.1.19.4, page 281
- The other: 9.1.15, last paragraph, page 279; 14.9.39.4 GR3, page 791
- Origin: in 2023 in a different form

### 21. Method signature omits clauses that method resolution compares

The signature of a method is said to hold everything needed to resolve a call, and is given as a closed list of clauses. The matching rules of the next clause compare three more: GROUP-USAGE, NULLABLE and SYNCHRONIZED. Two methods that differ only in one of these have equal signatures, which is forbidden in one class, although resolution could tell them apart.

- One place: 9.3.5.3 list item 6, page 288
- The other: 9.3.6 parameter rule 3e (page 291) and exact-match rule 3 (page 293); uniqueness rule for signatures at page 192
- Origin: new in this draft

### 22. NEAREST-EVEN for binary intermediates always demands a zero last bit

For standard-binary arithmetic NEAREST-EVEN rounds each inexact intermediate to the nearest value whose last bit is zero, in every case. Elsewhere the same phrase means the nearest value, and the even one only in a tie. The operations themselves are to follow the floating-point standard, which also has the tie condition, so the last bit of many inexact results differs.

- One place: 11.9.11.2 GR2c, page 325
- The other: 8.8.1.4.3 (operations as in ISO/IEC 60559, 5.4.1), page 222; also 11.9.11.2 GR3c, 14.7.4.3 GR5 (page 618), D.18.1 (page 1185)
- Origin: already in 2023

### 23. Record description of a derived file: required and optional

One rule demands at least one record description under the FD of a derived file. Another says what happens when there is none: the records of the contributing files pass through unchanged. If the first holds, the second can never apply, and the simplest use of a derived file is illegal.

- One place: 13.4.5.3 SR14, page 393
- The other: 13.4.5.4 GR10, page 394; SORT 14.9.43.3 SR14 and MERGE 14.9.27.4 GR14 also presume that it may be absent
- Origin: new in this draft

### 24. Constant entry may and may not refer to a report item

The report section forbids any clause of another section to refer to a report item, with two exceptions that do not help here, and the report entry rules list the only permitted uses of a data-name. The constant entry nevertheless has a rule for a data-name defined in the report section: it must be an elementary report item.

- One place: 13.8.6.2.3 (page 401) and 13.15.3 SR7 (page 409)
- The other: 13.10.3 SR11, page 405
- Origin: already in 2023

### 25. SOURCE for derived-file items is missing from the data description format

The SOURCE clause has general rules for an item of a derived file, and the annex shows such an entry. The records of a derived file are written as data description entries, and the complete format of that entry has no SOURCE clause. As written, the clause cannot legally be used where its rules apply.

- One place: 13.16.2 format 1, page 412-413
- The other: 13.18.54.1 and 13.18.54.4 GR3, page 539-540; D.34.2, page 1262
- Origin: new in this draft

### 26. PRESENT WHEN selects derived records but is barred at level 1

For a derived file PRESENT WHEN decides whether a whole record is transferred. A record is described at level 1, and a syntax rule forbids the clause at level 1 and 77. Below level 1 it may be written, but no rule says what record a clause on a mere item selects.

- One place: 13.16.3 SR19, page 415
- The other: 13.18.42.4 GR8 and 13.18.42.1 item 3, page 514-516; D.34.2, page 1263
- Origin: new in this draft

### 27. PICTURE demanded for the standard floating-point usages

A syntax rule lists the usages that take no PICTURE and requires a PICTURE for every other elementary item. The five usages FLOAT-BINARY-32, -64, -128 and FLOAT-DECIMAL-16, -34 are not in the list. The definition of numeric items and the annex treat such an item as complete without PICTURE.

- One place: 13.16.3 SR8, page 414
- The other: 8.5.2.12 item 2, page 208; D.19 examples, page 1190-1192
- Origin: already in 2023

### 28. Screen items: numeric or boolean VALUE provided for and barred

The screen entry rules accept a PICTURE with a numeric VALUE literal, and a boolean literal, for which they even give the implied PICTURE. The VALUE clause says that in the screen section the literal shall be alphanumeric, or national for usage national.

- One place: 13.17.3 SR7 and SR10, page 421
- The other: 13.18.64.3 SR15, page 573
- Origin: already in 2023

### 29. Dynamic-length UTF-8 items: described in the annex, barred by the rules

The annex counts dynamic-length items as one of three kinds of UTF-8 item and shows PICTURE U with DYNAMIC. The syntax rule of that clause allows only the symbols N and X, and the description of dynamic-length items allows only alphanumeric and national.

- One place: 13.18.19.3 SR1 (page 447) and 8.5.1.10.2 (page 201)
- The other: D.35.1 and D.35.4, page 1263-1265
- Origin: new in this draft

### 30. JUSTIFIED: exception for any truncation, or only for a real loss

When a value is too long for a JUSTIFIED item, the JUSTIFIED clause raises the truncation exception whatever is cut off. The general transfer rules raise it if something other than spaces is lost, and the exception table describes it the same way. Cutting two leading spaces gives an exception by one rule and none by the other.

- One place: 13.18.32.4 GR1, page 464
- The other: 14.6.8.5, page 598; Table 14 entry EC-DATA-TRUNCATION, page 609
- Origin: new in this draft

### 31. Last line of the page body: in the footing area or not

The LINAGE clause says that the footing area runs up to the page size inclusive. The WRITE statement raises the footing condition for printing in the footing area, but only while the line counter is less than the page size; at the last line it calls it page overflow instead. With FOOTING equal to the page size, which is allowed, the footing condition can never occur.

- One place: 13.18.34.4 GR2 and GR3, page 468
- The other: 14.9.54.4 GR26a and GR26b, page 870
- Origin: already in 2023

### 32. Null data in JSON GENERATE: written as null, or an error

JSON GENERATE writes a null item as the JSON value null. The rules for null data say that a null item or null group may be used only in a short list of ways, and JSON GENERATE is not among them; a statement that sends null data is unsuccessful and raises an exception. So the main use of null data in JSON is both defined and invalid.

- One place: 14.6.13.2 rule 2 (page 616), 13.18.38.4 GR3 (page 481), 8.4.3.4.4 GR1 (page 175)
- The other: 14.9.24.4 GR11i, page 719; 13.18.38.4 GR1 also names JSON GENERATE, page 480
- Origin: new in this draft

### 33. EDITING symbol: bare letter in the format, quoted in every example

The format writes the user-chosen symbol as character-1, beside operands that it calls literals, and the rule describes it as a basic letter. Every example writes it in quotation marks. A compiler that follows the format rejects the examples.

- One place: 13.18.41.2 format 1 (page 493) and 13.18.41.3 SR8 (page 494)
- The other: D.25, page 1238
- Origin: already in 2023

### 34. PICTURE precedence table lost the column for the symbol 9

The rules say that the permitted combinations of PICTURE symbols are those of Table 11. In the printed table the column for 9 as the first symbol is gone, so nothing may follow a 9: PIC 99, 9.99 and S9V9 are all illegal. Other rules and a note use exactly such strings as valid.

- One place: 13.18.41.3 SR2 (page 493) with Table 11 (page 511)
- The other: 13.18.41.3 SR26 NOTE 4 (page 496), 13.18.41.4 GR11 and GR15 (page 498-499)
- Origin: new in this draft

### 35. EDITING with one literal: sign symbol or simple insertion symbol

If the EDITING phrase gives a single literal, a syntax rule makes the chosen letter a fixed sign control symbol. The editing rules make it a simple insertion symbol, like the slash. The two classes have different rules on position, number and category.

- One place: 13.18.41.3 SR12 (with SR24), page 494-496
- The other: 13.18.41.5 rule 3, page 505; 13.18.41.4 GR7 and GR10, page 498
- Origin: already in 2023

### 36. PICTURE U with BYTE-LENGTH: repetition factor, or one bare U

For a UTF-8 item of fixed byte length one rule wants the symbol U with a single repetition factor, that is, a string such as U(20). Another says the string shall contain only one occurrence of U. All other places and the example use a bare U.

- One place: 13.18.41.3 SR40, page 497
- The other: 13.18.41.4 GR13, page 498; also 13.16.3 SR9d (page 414), D.35.3 (page 1264)
- Origin: new in this draft

### 37. NEGATIVE phrase of EDITING: two tables give opposite results

For an item with a NEGATIVE literal, the table on fixed insertion shows the literal for a positive value and the literal or spaces for a negative one. The table on floating insertion shows the reverse. The annex example of fixed insertion gives spaces for a positive value, against the table for that case.

- One place: 13.18.41.5 Table 9, page 506
- The other: 13.18.41.5 Table 10, page 508; D.25, page 1238
- Origin: already in 2023

### 38. VALUE of a numeric-edited item: only numeric literals, yet rules for nonnumeric ones

Syntax rule 7 says that the literals of a numeric-edited item shall be numeric. Syntax rules 8 and 9 and general rule 10 say what happens when the literal of such an item is alphanumeric or national. If the first rule holds, the others regulate something illegal; if they hold, the literal is legal.

- One place: 13.18.64.3 SR7, page 572
- The other: 13.18.64.3 SR8 and SR9, page 572; 13.18.64.4 GR10, page 577
- Origin: new in this draft

### 39. Unchecked nonfatal exception: outcome undefined, or the program simply carries on

The general rule says that if an exception occurs while checking is off, what follows is undefined unless the rules for a statement say otherwise. The subclause on nonfatal conditions says that execution continues as if the exception had not occurred. Checking is off by default, so this decides the normal case.

- One place: 14.6.13.1.1 first paragraph, page 602; A.2 item 36, page 1047
- The other: 14.6.13.1.4 first paragraph, page 605
- Origin: in 2023 in a different form

### 40. Check for infinity and NaN is inverted: exempt cases checked, ordinary use not

The rule says there is no check when none of four listed cases applies, and otherwise an infinity or NaN makes the result undefined and raises the exception. The four cases are those that must be exempt, such as asking whether the item is a NaN. So the test for NaN fails exactly when the answer is yes, and arithmetic on a NaN is never checked.

- One place: 14.6.13.2 rule 6, page 616
- The other: 8.8.4.4.4 GR5i, page 241; sign condition NOTE 2, page 245; Table 14 EC-DATA-NOT-FINITE, page 609
- Origin: new in this draft

### 41. Cursor position after an unsuccessful ACCEPT: updated, or undefined

ACCEPT says that the CURSOR item is updated to the final cursor position before any ON EXCEPTION statement runs. The description of the cursor locator says that its value is undefined after an unsuccessful ACCEPT, and the CURSOR clause has only a successful ACCEPT update the item.

- One place: 14.9.1.4 GR23, page 641
- The other: 9.2.5, page 285; SPECIAL-NAMES GR15, page 349; A.2 item 8, page 1045
- Origin: already in 2023

### 42. CALL of a missing program with ON EXCEPTION but no TURN: undefined, or handled

CALL now says that if the program cannot be found and the exception condition was not enabled, the continuation is undefined, with no exception for a CALL that has ON EXCEPTION. The tutorial says that phrases such as ON EXCEPTION are always enabled and work exactly as in earlier standards.

- One place: 14.9.4.4 GR3b last sentence, page 651
- The other: D.16.2, page 1180
- Origin: new in this draft

### 43. Successful DELETE FILE: ON EXCEPTION is executed, and ON EXCEPTION is ignored

Two rules begin with the same words, "if the execution of the DELETE FILE statement is successful". One then transfers control to the ON EXCEPTION statements, the other runs NOT ON EXCEPTION and ignores ON EXCEPTION. The transfer of control after an unsuccessful statement has no rule.

- One place: 14.9.10.4 GR20, page 667
- The other: 14.9.10.4 GR21, page 667
- Origin: already in 2023

### 44. INITIALIZE excludes function-pointers in one rule and sets them to NULL in others

INITIALIZE first excludes every item that MOVE cannot receive, except some listed categories; function-pointer is not listed. The rules for the sending value, the kind of implicit statement and the table of defaults all provide NULL for function-pointers.

- One place: 14.9.20.4 GR5a1, page 698, and GR5c1a, page 699
- The other: 14.9.20.4 GR4, page 698, GR6a1, page 699, and the table of GR6c, page 700
- Origin: already in 2023

### 45. INITIALIZE to VALUE of a dynamic-length item: length zero, or length of the value

INITIALIZE says that a dynamic-length item gets length zero when it is initialized. With the VALUE phrase it also sends the literal of the VALUE clause in a MOVE, which gives the item the length of the literal, and requires the same result as the initial value.

- One place: 14.9.20.4 GR7, page 700
- The other: 14.9.20.4 GR6a4, page 699; 8.5.1.10.5 rule 3, page 202
- Origin: already in 2023

### 46. INSPECT BACKWARD: next position called leftmost in one rule, rightmost in another

After a match in a backward scan, one rule makes the character to the left of the match the new leftmost position, from which matching runs to the right. That would reach back into the characters just matched. The start rule and the end rule treat the position as the rightmost one, so that matches cannot overlap.

- One place: 14.9.22.4 GR8b, GR8c and NOTE 2, page 706
- The other: 14.9.22.4 GR8a and GR8d, page 706
- Origin: already in 2023

### 47. JSON GENERATE: the format and all its examples order the operands oppositely

The format names the receiving text first and the source after FROM. Every example in Annex D names the source first and the receiver after INTO, a word the format does not have. No example is valid by the format.

- One place: 14.9.24.2 with SR1 and SR3, page 716
- The other: D.37.2 to D.37.5, from page 1268
- Origin: new in this draft

### 48. JSON GENERATE raises EC-DATA-INVALID, which is not defined anywhere

Invalid data met by JSON GENERATE raises EC-DATA-INVALID. The table of exception names has no such name, so its fatality is unknown and a program cannot enable or handle it. For invalid numeric or boolean sending data the general rules raise EC-DATA-INCOMPATIBLE.

- One place: 14.9.24.4 GR11n, page 720
- The other: 14.6.13.1.6 Table 14, page 609; 14.6.13.2 rules 4 and 5, page 616
- Origin: new in this draft

### 49. JSON GENERATE SUPPRESS: elementary items only, or groups too

One rule says SUPPRESS identifies elementary items. The syntax rule allows any subordinate item, and the next general rule requires an elementary item only when WHEN is present. So it is open whether a whole group may be suppressed.

- One place: 14.9.24.4 GR7, page 718
- The other: 14.9.24.3 SR8, page 717; 14.9.24.4 GR8, page 718
- Origin: new in this draft

### 50. JSON GENERATE: which ignored items leave nothing to generate

A group must have at least one elementary item not ignored by general rule 7. That rule is about SUPPRESS; the items called ignored are listed in syntax rule 9. The two readings differ when every item of a group is suppressed, or when it has only FILLER items.

- One place: 14.9.24.4 GR5, page 717
- The other: 14.9.24.4 GR7, page 718; 14.9.24.3 SR9, page 717
- Origin: new in this draft

### 51. END-LOCK ends the LOCK statement but is not a reserved word

The LOCK format and the table of scope terminators use END-LOCK as a keyword. The reserved word list has other END- words and not this one, and it is not context-sensitive either. A program could therefore use it as a data-name.

- One place: 14.9.26.2, page 727; Table 13, page 589
- The other: 8.9, page 252; 8.10, page 256
- Origin: new in this draft

### 52. A failed LOCK gives status 55 with the condition of status 6x

A LOCK that fails sets status 55 and raises EC-I-O-FILE-SHARING. Elsewhere the first digit decides the condition, and 5 belongs to EC-I-O-RECORD-OPERATION; UNLOCK pairs 55 with that name. A handler for one name is not reached by the other.

- One place: 14.9.26.4 GR3, page 727
- The other: 9.1.13.1, page 270; 9.1.13.8 item 5, page 276; Table 14; 14.9.50.4 GR2, page 845
- Origin: new in this draft

### 53. De-editing MOVE: must the edited content pass the NUMERIC test?

The new MOVE rule treats a numeric-edited sender as invalid if it fails the numeric class test. For an item that is not numeric that test allows only digits, so a normal edited value such as 1,234.50 fails. The rule on incompatible data rejects only content that editing could not have produced.

- One place: 14.9.28.4 GR6, page 738
- The other: 14.6.13.2 rule 7, page 616; 14.9.28.4 GR7d1, page 739; 8.8.4.4.4 GR5o2, page 242
- Origin: new in this draft

### 54. Derived file: contributing files opened together, or one after another

Opening a derived file opens its contributing files in order, and a missing one makes the OPEN fail. The next rule says that all records of one file are processed before the next file is opened. Records are processed only later, by READ.

- One place: 14.9.30.4 GR10 and GR11, page 750
- The other: 14.9.30.4 GR12, page 750
- Origin: new in this draft

### 55. PERFORM VARYING with AFTER: reset the inner variable first or last

With TEST BEFORE the rule resets the inner variable and then steps the outer one. The flow chart steps the outer one first. If the inner variable starts from the outer one, the loop runs over different values.

- One place: 14.9.31.4 GR13e2 a to c, page 760
- The other: D.27 Figure D.12, chart on page 1244
- Origin: already in 2023

### 56. Exception-checking PERFORM: where control goes after WHEN OTHER

One sentence says that after WHEN OTHER control goes to the end of the PERFORM. The next describes the same moment and sends control by another rule, which for a nonfatal condition resumes after the failing statement.

- One place: 14.9.31.4 GR18, first sentence on completion, page 761-762
- The other: 14.9.31.4 GR18, second sentence on completion, with GR20, page 762
- Origin: already in 2023

### 57. Position kept after a lock conflict cannot be used by READ NEXT

When READ meets a locked record, the file position is expressly kept. The next sequential READ nevertheless fails with status 46, because the previous READ was unsuccessful. So the kept position serves nothing.

- One place: 14.9.33.4 GR11a and e, page 767
- The other: 14.9.33.4 GR23, page 769; 9.1.13.7 item 6b, page 275
- Origin: already in 2023

### 58. Relative key too small: status 14 is overwritten by 10

If the record number does not fit the relative key item, the status is set to 14 and processing goes on by the at end rule. That rule begins by setting the status to 10. Followed in order, a program never sees 14.

- One place: 14.9.33.4 GR23 relative d, page 771
- The other: 14.9.33.4 GR26a, page 772
- Origin: already in 2023

### 59. RECEIVE that times out is successful but has no sender and no length

When the waiting time ends without a message, RECEIVE is successful by GR2. By GR1a and GR3 every successful RECEIVE sets the tag to the requestor and the length item to the length of the message. After a timeout there is neither a requestor nor a message.

- One place: 14.9.34.4 GR2, page 776
- The other: 14.9.34.4 GR1a, GR3, page 775
- Origin: already in 2023

### 60. RESUME NEXT STATEMENT in a nested statement: next statement or the one after

RESUME AT NEXT STATEMENT continues after the end of the "applicable statement". GR2a1 says that this is the statement in which the condition was raised; the new wording of GR2a3 says that for a contained statement it is the next imperative statement. Continuing after that one skips a statement that should run.

- One place: 14.9.36.4 GR2a with GR2a3, page 780
- The other: 14.9.36.1; 14.9.36.4 GR2a1, page 779
- Origin: new in this draft

### 61. SEARCH VARYING an index data item: incremented, or always unsuccessful

SEARCH may vary an index data item, and one rule says how it is incremented. A new rule beside it says that the search is unsuccessful when the item is not numeric. An index data item is of class index and never numeric, so every such search would fail.

- One place: 14.9.40.4 GR3b2, page 796
- The other: 14.9.40.4 GR3b1; 14.9.40.3 SR5, page 796
- Origin: new in this draft

### 62. SEND raises EC-MCS-NO-RECEIVER, a name missing from the exception table

When the tag of a reply identifies no requestor, SEND raises EC-MCS-NO-RECEIVER. The table of exception-names does not have this name. It has EC-MCS-NO-REQUESTER, assigned to RECEIVE, which no rule raises.

- One place: 14.9.41.4 GR8, page 801
- The other: 14.6.13.1.6 Table 14, page 612
- Origin: already in 2023

### 63. SET for message tags moves the value in the wrong direction

The format is SET data-name-4 TO data-name-5 or NULL, which makes data-name-4 the receiver as in every other SET. The general rules move data-name-4 to data-name-5, and for NULL they set data-name-5, which is not written in that case.

- One place: 14.9.42.2 format 17, page 805
- The other: 14.9.42.4 GR43, GR44, page 818
- Origin: already in 2023

### 64. SORT GIVING pads output records by the description of the input file

Short records written to a longer fixed-length output file are filled with spaces. Whether these are national or alphanumeric spaces is decided by the record description of the input file, file-name-2, although the rule is about the output file, and with an input procedure there is no file-name-2.

- One place: 14.9.43.4 GR16a, GR16b, page 827
- The other: 14.9.43.4 GR16 lead, page 827
- Origin: already in 2023

### 65. UNSTRING of a national item into a national numeric item: allowed and refused

SR4 allows a receiving item of usage national and category numeric. SR3 says that if any operand is of category national, all shall be of category national, and it includes the receiving item. A numeric item is never of category national.

- One place: 14.9.51.3 SR3, page 846
- The other: 14.9.51.3 SR4, page 846
- Origin: already in 2023

### 66. WRITE FROM a boolean function: forbidden by one rule, permitted by another

SR4 says that a function in the FROM phrase shall be alphanumeric or national. SR11 says that without the FILE phrase it may be alphanumeric, boolean or national.

- One place: 14.9.54.3 SR4, page 864
- The other: 14.9.54.3 SR11 (REWRITE SR9 agrees), page 865
- Origin: already in 2023

### 67. WRITE to a relative file beyond its limit: status 34 or 24

For random or dynamic access, a relative key less than 1 or above the highest permitted number gives status 34, a permanent error. Another rule of the same statement gives status 24, an invalid key condition, for a write outside the boundaries of the file. With 34 the INVALID KEY phrase does not run, with 24 it does.

- One place: 14.9.54.4 GR29b, page 871
- The other: 14.9.54.4 GR33b; 9.1.13.5 rule 4; 9.1.13.6 rule 3, page 872
- Origin: already in 2023

### 68. WRITE at end of page: continuation is undefined and also defined

GR27a now says that after either kind of end-of-page condition the continuation of execution is undefined. GR27b to GR27e, for the same event, say exactly where control goes in every case, first of all to the END-OF-PAGE statement.

- One place: 14.9.54.4 GR27a, page 870
- The other: 14.9.54.4 GR27b to GR27e, page 870
- Origin: new in this draft

### 69. LINAGE: the last line of the page body can be written, and cannot

The LINAGE clause gives the number of lines that may be written on a page. WRITE treats the page as full as soon as the line counter equals that number and moves the line to the next page. The last line is then never written by WRITE AFTER ADVANCING.

- One place: 14.9.54.4 GR26a, page 870
- The other: 13.18.34.4 GR2; lead of WRITE GR26, page 467
- Origin: already in 2023

### 70. Too many function arguments: nonfatal exception, fatal processing

When a function has more arguments than the implementor allows, processing continues by the rules for fatal exceptions and EC-ARGUMENT-OCCURRENCES is raised. The exception table marks this condition as nonfatal, and nonfatal conditions have their own rules, which let the program go on.

- One place: 15.3, page 877
- The other: 14.6.13.1.6 Table 14, page 608
- Origin: new in this draft

### 71. SECONDS-PAST-MIDNIGHT must return one constant value, and the current time

With standard arithmetic in effect, a numeric function returns the same value for all references with the same arguments in one execution, except for four named functions. SECONDS-PAST-MIDNIGHT is numeric, has no arguments and is not named, yet its own rule says that it returns the current time of day.

- One place: 15.4.1, page 883
- The other: 15.82.4 RV2, page 991
- Origin: already in 2023

### 72. CONCAT can return an alphabetic value, but no alphabetic function type exists

If all arguments are alphabetic, CONCAT returns an alphabetic value, and its own type table says so. The list of function types has no alphabetic type, and the summary table gives CONCAT only the types alphanumeric and national.

- One place: 15.19.4 RV3 and 15.19.1, page 907
- The other: 15.2 and Table 25, page 874
- Origin: already in 2023

### 73. EXCEPTION-STATUS returns 31 characters, but exception-names may be longer

EXCEPTION-STATUS returns the exception-name in a string of 31 characters. A user-defined exception-name is a COBOL word of up to 63 characters. A longer name does not fit, and no rule says that it is cut.

- One place: 15.34.3 RV1, page 932
- The other: 8.3.2.1 and 14.6.13.1.1, page 136
- Origin: already in 2023

### 74. LENGTH of a dynamic-length national item: bytes or national positions

LENGTH counts national characters for an item of usage national. For a dynamic-length item it returns the current length in bytes. A dynamic-length national item falls under both rules, and the numbers differ when a national character takes more than one byte.

- One place: 15.51.4 RV6, page 952
- The other: 15.51.4 RV2 and 15.51.1, page 952
- Origin: already in 2023

### 75. NUMVAL-C: which currency string applies when argument-2 is omitted

Without argument-2, rule 3 says that the program's one currency string is either the default currency sign or the string given in SPECIAL-NAMES. Rule 4a then lets the argument contain only the default currency sign. In a program with CURRENCY SIGN "EUR", "EUR 12.50" is therefore good by the purpose of rule 3 and bad by rule 4a.

- One place: 15.70.3 AR3, page 976
- The other: 15.70.3 AR4a, definition of currency, page 977
- Origin: already in 2023

### 76. TRIM: the format allows one trim string, the rules allow several

In the general format the repetition dots follow the ANYCASE bracket only, so the trim string can be written once and ANYCASE any number of times. The returned value rules define what happens with several trim strings, and the note and Annex D use two and three. A compiler that follows the format rejects source that the rules describe.

- One place: 15.98.2, page 1013
- The other: 15.98.4 RV5 and NOTE, page 1014; 15.98.3 AR4, page 1013; D.7.3, page 1147
- Origin: new in this draft

### 77. Repeating a word in COBOL-WORDS directives: earlier one ignored, or an error

The annex says that when a word of a COBOL-WORDS directive was already used in an earlier directive, the earlier one is ignored. The syntax rules forbid the repeat for the new word of EQUATE, the replaced word of SUBSTITUTE and the word of RESERVE. The same source is accepted by one text and illegal by the other.

- One place: D.12.1, page 1164
- The other: 7.3.10.3 SR6 b, d, f and g, page 96
- Origin: new in this draft

### 78. File record of one nullable item: allowed at level 1, or a group

The annex says that when a file's record is a single item that can be null, the record must be a strongly typed group holding that item. The NULLABLE clause is allowed on level 1 in the file section, and no rule for an ordinary file asks for a strongly typed record.

- One place: D.17, page 1185
- The other: 13.18.38.3 SR1, page 480; 13.16.3 SR21, page 415
- Origin: new in this draft

### 79. Derived files: the example uses an EXCLUDE clause that does not exist

The only example of choosing record types for a derived file writes EXCLUDE on a record. No format, rule or word list of the draft has such a clause. The example also excludes the type 1 record although it says the derived file keeps only type 1.

- One place: D.34.2, page 1263
- The other: 13.16.2 format 1, page 412; 13.4.5.4 GR7, GR10 and GR11, page 394
- Origin: new in this draft

### 80. Derived files: items not mentioned in the new record are kept, or dropped

The annex says items of the contributing record are redefined or deleted by writing a new entry of the same name, so the items not written stay. The rules move each record into the derived file's own record as by MOVE CORRESPONDING, so only the items written there receive data. The two give different records.

- One place: D.34.2, first paragraph and the note, page 1262
- The other: 13.4.5.4 GR11b, page 394
- Origin: new in this draft

### 81. Derived files: PRESENT WHEN shown on level 1, where the rules forbid it

The example puts PRESENT WHEN on the level 1 entries of the contributing file. A syntax rule forbids the clause on level 1. The rules also take the condition from the derived file, not from the contributing file.

- One place: D.34.2, page 1263
- The other: 13.16.3 SR19, page 415; 13.4.5.4 GR11b, page 394
- Origin: new in this draft

## Minor (140)

### 82. The definition of the COBOL character repertoire leaves out UTF-8 literals

The definition says all source text except comments and the content of alphanumeric and national literals is written in the COBOL character repertoire. Clause 8.1.2 lets the content of a UTF-8 literal hold any character of the coded character set. A UTF-8 literal is therefore bound to the repertoire by one text and free of it by the other.

- One place: 3.39, page 36
- The other: 8.1.2, page 125
- Origin: new in this draft

### 83. Does every exception-name have a status indicator, or only the lowest level

The definition says an exception status indicator exists for each exception-name. The rules on exception handling say that only the lowest-level names have one. Group names such as EC-SIZE and EC-ALL are exception-names, so they have an indicator by the first text and none by the second.

- One place: 3.79, page 40
- The other: 14.6.13.1.1, paragraph on the hierarchy of names, page 603
- Origin: already in 2023

### 84. Sequential access is defined as the order of writing, also for keyed files

The definition says that sequential access obtains records in the order in which they were written. The clause on access modes says that a relative file is read by record number and an indexed file by key. For an indexed file written with keys C, A, B the two orders differ.

- One place: 3.176, page 49
- The other: 9.1.8.2, page 268
- Origin: already in 2023

### 85. The definition of zero-length literal leaves out UTF-8 literals

The definition of a zero-length literal names alphanumeric, boolean and national literals only. The literal rules call an empty UTF-8 literal a zero-length literal too. Rules that forbid or treat a zero-length literal use the defined term.

- One place: 3.193, page 51
- The other: 8.3.3.1; 8.3.3.6.4 GR4 and GR6, page 154
- Origin: new in this draft

### 86. Literal continuation by column 7 is called obsolete but is not listed as obsolete

A note says that continuing a literal with the fixed continuation indicator is an obsolete feature. The conformance clause says that the obsolete elements are those listed in F.2, and F.2 does not list it. A compiler must offer a warning for obsolete elements, so the two texts differ on whether this one gets it.

- One place: 6.3.5 NOTE, page 68
- The other: 4.2.13, page 55; F.2, page 1289-1290
- Origin: new in this draft

### 87. PAGE directive: a fixed processing stage, or one the implementor chooses

The table of directives puts PAGE in the text manipulation stage. The clause on the PAGE directive says that the implementor defines the stage. The choice that one text gives is taken away by the other.

- One place: 7.1, table of directives, page 73
- The other: 7.3.20.1, page 117
- Origin: the 2023 text was changed here

### 88. REF-MOD-ZERO-LENGTH directive: two different processing stages

The table of directives puts REF-MOD-ZERO-LENGTH in the compilation stage. The directive's own clause says that it is processed in the text manipulation stage. One directive cannot belong to both.

- One place: 7.1, table of directives, page 73
- The other: 7.3.24.1, page 121
- Origin: already in 2023

### 89. The macro quotation examples do not show what the rule produces

The rule says that the single-quotation operator turns the whole argument into one single-quoted literal and escapes quotes inside it. In the annex the argument abc xyz comes out with abc outside the literal and xyz in double quotes, and the next example also uses double quotes with nothing escaped. The examples cannot come from the rule.

- One place: 7.2.5.4 GR2, GR3, page 85-86
- The other: D.38.5, page 1279
- Origin: new in this draft

### 90. Do macro quotation and joining use the argument before or after expansion

The rules of the operators say that quoting and joining use the argument as written, before any macro inside it is expanded. The rules of the invocation say that all arguments are expanded first and that the expanded text can be quoted. For an argument that is itself a macro invocation the results differ.

- One place: 7.2.5.4 GR2, GR4, page 85-86
- The other: 7.2.6.4 GR4 b) and d) 1, page 87-88
- Origin: new in this draft

### 91. What a compiler directive is made of leaves out literals and expressions

One rule says that a directive consists of directive words, system-names and user-defined words. A later rule of the same list regulates literals in directives, and several directive formats require literals or expressions. The first rule does not allow what the others need.

- One place: 7.3.3 SR6, page 89
- The other: 7.3.3 SR10, page 90; formats of COBOL-WORDS, DEFINE, EVALUATE
- Origin: already in 2023

### 92. COBOL-WORDS protects OBJECT-ID, a word that COBOL does not have

A rule lists words that a program may not redefine, among them OBJECT-ID. The same rule already limits the operand to words of the language, and OBJECT-ID is in none of the word lists. The ban can never apply, while the real word OBJECT stays open.

- One place: 7.3.10.3 SR4, page 95
- The other: 8.9, page 254; 8.10, page 256-259; 8.11, page 260-261
- Origin: new in this draft

### 93. The EQUATE example has its two words the wrong way round

The rules put the existing COBOL word first and the new synonym second. The example writes EQUATE MOVE-IT WITH MOVE to make MOVE-IT a synonym of MOVE. The rules reject both operands of the example.

- One place: 7.3.10.3 SR4, SR5, page 95-96; 7.3.10.4 GR2, page 99
- The other: D.12.2, page 1164
- Origin: already in 2023

### 94. A COBOL-WORDS rule speaks of a word made reserved by UNDEFINE

A rule tells what happens when RESERVE names a word that UNDEFINE made reserved. UNDEFINE does the opposite: it makes a word no longer reserved. The condition can never be met.

- One place: 7.3.10.4 GR6, page 99
- The other: 7.3.10.4 GR3, page 99
- Origin: new in this draft

### 95. FLAG-14 compares 2014 with 2023, or 2014 with the new standard

The introduction says that FLAG-14 flags differences between the 2014 and the 2023 standard. The general rule says the differences are between 2014 and this document, which is the edition after 2023. A change made only in the new edition is covered by one text and not by the other.

- One place: 7.3.14.1, page 108; F.2 item 1, page 1289
- The other: 7.3.14.4 GR1, page 108
- Origin: new in this draft

### 96. Two FLAG-14 options have other names in the rules than in the format

The format has the options NUM-ED-ZERO-FIGCONST and VALUE-FIG-CON-LENGTH. The rules that say what each option flags call them NUM-ED-ZERO-FIG-CONSTANT and VALUE-FIG-CON-NO-LENTH. The source can use only one spelling.

- One place: 7.3.14.2, page 108
- The other: 7.3.14.4 GR4 g), k), page 109
- Origin: already in 2023

### 97. The list of incompatible changes omits the one change that FLAG-23 flags

A note to the FLAG-23 directive says that E.2 lists all changes that can affect existing programs. The only option of FLAG-23 is for moving an ALL literal to a numeric item, which 2023 allowed and the draft forbids. E.2 does not list that change.

- One place: 7.3.15.4 NOTE and GR4 b), page 111; 14.9.28.3 SR5, page 735
- The other: E.2, page 1281-1285, item 15
- Origin: new in this draft

### 98. MODE is a new function name and also a reserved word

One rule lets function names serve as user-defined words, with four exceptions that are also reserved words. The new function MODE is a fifth such name and is not among the exceptions. As a function name it may name a data item; as a reserved word it may not.

- One place: 8.3.2.1 rule 5, page 136
- The other: 8.9, page 253; 8.3.2.1 rule 1, page 136; 15.66
- Origin: new in this draft

### 99. The macro symbols are reserved words in one list and missing from the other

The clause on reserved words counts the special characters among them and lists the macro symbols there. The list of all reserved words ends with the special characters and has none of the macro symbols. The two lists of one set differ.

- One place: 8.3.2.4.2, page 145
- The other: 8.9, page 255
- Origin: the 2023 text was changed here

### 100. UTF-8 literal: the format puts the escape sequence outside the quotes

The format of a UTF-8 literal prints the optional Unicode escape once, after the closing quotation mark. The rules make the escape part of the literal's content, and the examples write it between the quotation marks. Source written to the format does not match source written to the examples.

- One place: 8.3.3.6.2 format 1, page 152
- The other: 8.3.3.6.4 GR4, GR5, page 154; examples page 1265 and D.36.2, page 1267
- Origin: new in this draft

### 101. Opening delimiters of UTF-8 literals are missing from the separators

UTF-8 literals start with U or UX directly before the quotation mark. The rule that lists the opening delimiters of literals names the B, N, X, BX and NX forms and no U form. By the list the U would not belong to the literal.

- One place: 8.3.5 rule 5, page 158
- The other: 8.3.3.6.2, page 152
- Origin: new in this draft

### 102. The function-address identifier is not among the formats of an identifier

One clause defines ADDRESS OF FUNCTION as an identifier format that yields the address of a function. The general format of identifier, and the rule that explains its address form, admit only data addresses and program addresses. By that format ADDRESS OF FUNCTION is not an identifier and cannot be written where one is asked for.

- One place: 8.4.3.1.2 Format 9 and 8.4.3.1.3 SR10, page 166
- The other: 8.4.3.13, page 183
- Origin: already in 2023

### 103. A function argument may be a keyword, or only an identifier, literal or expression

The syntax rule for a function reference says that an argument is an identifier, a literal, a boolean expression or an arithmetic expression. The chapter on intrinsic functions says that an argument can be required to be a keyword, a type declaration or a mnemonic-name. None of those three is in the first list.

- One place: 8.4.3.2.3 SR8, page 169
- The other: 15.3, page 875
- Origin: already in 2023

### 104. Intrinsic functions return an elementary item, but MODE returns a group

Two general rules say that an intrinsic function yields an elementary data item. The new function MODE returns an alphanumeric group with two counters and a table, and the list of function types now has a type for such groups. The general rules were not changed.

- One place: 8.4.3.2.4 GR1, page 170; 15.4, page 882
- The other: 15.66.4 RV2, page 969; 15.2 item 2, page 874
- Origin: new in this draft

### 105. Inline method invocation on a universal object reference: forbidden, yet given rules

The syntax rule says that an inline method invocation may not use a universal object reference. The clause on user-defined words says how the method name is mapped when an inline method invocation does use one. That case can never arise.

- One place: 8.4.3.5.3 SR2, page 175
- The other: 8.3.2.2, page 139
- Origin: already in 2023

### 106. SUPER: the method search starts at the class of the wrong object

SUPER stands for the object on which the current method was invoked, and the search is meant to go to its superclasses. The rule for the search names instead the class of the object that invoked that object, which is the caller. The caller can be of an unrelated class, or a program with no class at all.

- One place: 8.4.3.9.4 GR3, page 179
- The other: 8.4.3.9.4 GR1 and NOTE 2, page 179; 14.9.23.3 SR4
- Origin: already in 2023

### 107. Condition-name with subscripts: the reference names Qualification instead of Subscripts

The rule says that a qualified condition-name with subscripts is defined in the clause on qualification. The format with exactly that name is in the clause on subscripts. The clause named does not define it.

- One place: 8.4.4.3 SR2, page 187
- The other: 8.4.2.3.2 Format 2, page 163
- Origin: already in 2023

### 108. Library-name and text-name: user-defined words in one place, system-names in another

The clause on the scope of names lists library-name and text-name among the user-defined words. The clause on system-names lists both as system-names, and the list of user-defined words has neither.

- One place: 8.4.6.1, page 188
- The other: 8.3.2.3.1, page 143; list in 8.3.2.2, page 137
- Origin: already in 2023

### 109. Which data is in the last-used state: parameters or only static and external data

The clause on persistence says that parameters and returning items are in the last-used state when a program or function starts, and that they have the persistence of the argument, which can be automatic. The clause on program state says that only static and external data are in that state. An automatic item passed as an argument is a case where both cannot be true.

- One place: 8.6.4, page 213
- The other: 14.6.2.3.3, page 593
- Origin: already in 2023

### 110. Comparing an integer with a UTF-8 operand is missing from the permitted comparisons

The list of comparisons that are defined pairs an integer with an alphanumeric or national operand. A later clause gives rules for comparing an integer with an alphanumeric, national or UTF-8 operand. By the list the last pair does not exist.

- One place: 8.8.4.2.1 item 7, page 230
- The other: 8.8.4.2.6, page 233
- Origin: new in this draft

### 111. Equivalence of type definitions: the reference leads to a clause without the definition

The comparison of strongly-typed groups depends on whether their types are equivalent "according to" the clause on strongly-typed group items. That clause does not define equivalence. The definition stands two subclauses earlier, in the general part.

- One place: 8.8.4.2.13, page 236
- The other: 8.5.3.1, page 209 and 210; 8.5.3.3, page 210
- Origin: already in 2023

### 112. Strongly-typed groups of different types: the comparison is illegal, yet its result is given

A syntax rule says that when one operand is a strongly-typed group, both must be of the same type. A later rule says that when the types differ, any comparison is unequal. The second rule can never apply, because such source is already invalid.

- One place: 8.8.4.2.13, page 236
- The other: 8.8.4.2.3 SR1, page 232
- Origin: already in 2023

### 113. Class conditions on strongly-typed groups: a note excludes them, CONTAINS NULL needs them

A note says that strongly-typed groups cannot be used in class conditions at all. The new class condition CONTAINS NULL has no such restriction, and the annex recommends it for testing groups that hold nullable items. A group parameter with nullable items must even be strongly typed.

- One place: 8.8.4.4.1 NOTE, page 238
- The other: 8.8.4.4.3 SR10, page 240; D.17, page 1184; 14.8.2.2
- Origin: new in this draft

### 114. Exception-names "only" in five places, but two more formats take them

The clause on context-sensitive words says that exception-names may appear only after RAISE, after RAISING in GOBACK and EXIT PROGRAM, in USE, in WHEN and in TURN. The procedure division header and the SEND statement also have a RAISING phrase with an exception-name.

- One place: 8.10, page 256
- The other: 14.2.1, page 583; 14.9.41.2 format 2, page 799
- Origin: already in 2023

### 115. The table of context-sensitive words omits constructs that use the words

The table ties each context-sensitive word to the constructs in which it is reserved. Several formats use a word in a construct that the table does not name: NORMAL in GOBACK, SECONDS in RECEIVE, NAME and IGNORING in JSON PARSE, BYTE-LENGTH in PICTURE, UTF-8 in USAGE and GROUP-USAGE.

- One place: 8.10, page 256 to 259
- The other: 14.9.18.2, page 690; 14.9.34.2; 14.9.25.2, page 721; 13.18.41.3 SR40, page 497; 13.18.61.2; 13.18.29.2
- Origin: the 2023 text was changed here

### 116. The new function MODE is missing from the list of intrinsic functions

The draft adds the function MODE, defines it in a clause of its own and names it in two other places as new. The list of intrinsic function names and the summary table of functions both go from MOD to MODULE-NAME without it.

- One place: 8.11, page 260; 15.6 Table 25, page 890 and 891
- The other: 15.66, page 969; 7.3.10.3 SR7 e); E.2 item 13, page 1283
- Origin: new in this draft

### 117. REWRITE named for files open for output or extend, where it is never allowed

The description of the record area says that for a file open for output or extend the record is available until a successful WRITE or REWRITE. A REWRITE needs a file open for input-output and fails with status 49 in every other mode. The successful REWRITE that the first text mentions cannot happen.

- One place: 9.1.2, page 265
- The other: 14.9.38.4 GR3, page 784
- Origin: already in 2023

### 118. ACCESS MODE and FILE STATUS assigned to the file description entry

Two descriptions say that the ACCESS MODE clause and the FILE STATUS clause belong to the file description entry (FD). Both clauses are part of the file control entry (SELECT), and the FD has neither.

- One place: 9.1.8.1, page 268; D.2.3.4.2, page 1093
- The other: 12.4.5.5, page 366; 9.1.13.1, page 270
- Origin: already in 2023

### 119. Annex D omits LOCK from the statements that set the I-O status

The rule on the I-O status lists the statements that set it, and LOCK is one of them. Annex D says that the status is affected only by a list of statements in which LOCK is missing.

- One place: 9.1.13.1, page 270
- The other: D.2.3.4.2, page 1093
- Origin: new in this draft

### 120. Rewriting a shorter record in a line sequential file: status 44 or padding

The list of status codes says that status 44 is set when a record rewritten to a sequential file has another size than the old one. The REWRITE statement says that in a line sequential file a shorter record is filled with spaces to the old length and written. A line sequential file is a sequential file.

- One place: 9.1.13.7 item 4 b), page 275
- The other: 14.9.38.4 GR17 c), page 787
- Origin: already in 2023

### 121. Status 61 list omits a file already open for output

An OPEN with SHARING WITH READ ONLY must fail when another connection has the file open in any mode other than input, and the OPEN table includes output. The list of violations behind status 61 names only the modes I-O and extend for this case.

- One place: 9.1.13.9 item 1 d), page 276
- The other: 9.1.15 item 2, page 279; 14.9.30 Table 23, page 748
- Origin: already in 2023

### 122. COMMIT and ROLLBACK named as releasing the lock of a LOCK statement

One clause says that a file locked by the LOCK statement stays locked until UNLOCK, COMMIT, ROLLBACK or the closing of the file. The LOCK statement says that only UNLOCK, CLOSE and the end of the run unit release it. COMMIT and ROLLBACK are thus named in one place and excluded in the other.

- One place: 9.1.16, page 279
- The other: 14.9.26.4 GR2, page 727
- Origin: new in this draft

### 123. Two names for the exception when APPLY COMMIT is barred

When a program with an APPLY COMMIT clause is started from a recursive program or during a sort, an exception is raised. The overview of commit and rollback calls it EC-FLOW-APPLY. The rules of the clause and the table of exceptions call it EC-FLOW-APPLY-COMMIT, and the short name is not in the table.

- One place: 9.1.19.7, page 281
- The other: 12.4.6.3.4 GR3 and GR4, page 383; Table 14, page 610
- Origin: the 2023 text was changed here

### 124. Message-tag passed by value can never match a method parameter

INVOKE and the procedure division header let a message-tag be passed by value. Method resolution then asks that every parameter which is not an index, object or pointer be able to receive the argument in a MOVE. MOVE does not accept message-tags, so no method would ever match.

- One place: 9.3.6 parameter rules 4d and 5d, page 291-292
- The other: 14.9.28.3 SR1, page 735; with INVOKE SR15 (page 713) and 14.2.2 SR2 (page 583)
- Origin: already in 2023

### 125. References to the LINE clause lead to the LINAGE clause

Four places in the report writer rules send the reader to 13.18.34, LINAGE clause, for matters of the LINE clause, 13.18.35. LINAGE describes the page of an ordinary file and does not apply to a report.

- One place: 13.15.2 table (page 408); 13.18.39.4 GR13 (page 488); 13.18.42.4 GR3b and GR3d (page 515)
- The other: 13.18.35.4 GR3 and GR4, page 472
- Origin: new in this draft

### 126. PRESENT WHEN stands twice in the data description format

The entry format has PRESENT WHEN as a clause of its own and again inside the validation clauses, both with condition-3. Read literally it may be written twice in one entry, and the validation form is called condition-2 in its own clause.

- One place: 13.16.2 format 1, page 412
- The other: 13.16.2 validation-clauses, page 413; 13.18.42.2 format 2, page 514
- Origin: new in this draft

### 127. Capacity item: never a receiving item, or receiving in SET

A syntax rule forbids storing into the capacity item except with the SET format made for it. The general rule on the same item forbids it without the exception.

- One place: 13.18.39.4 GR15, page 489
- The other: 13.18.39.3 SR33, page 485; 14.9.42.2 format 14, page 804
- Origin: already in 2023

### 128. Index range rule for dynamic tables uses an operand they lack

The minimum range of an index is given in terms of integer-2, under a heading that includes the dynamic table format. That format has integer-4 and integer-5 and no integer-2.

- One place: 13.18.39.4 GR2, page 485
- The other: 13.18.39.2 format 4, page 482
- Origin: already in 2023

### 129. EDITING: literals of POSITIVE and NEGATIVE exchanged in the rules

In the PICTURE format literal-2 belongs to NEGATIVE and literal-3 to POSITIVE. Two rules use them the other way round, one of them to say how many spaces stand for the sign phrase that is not given.

- One place: 13.18.41.2 format 1, page 493
- The other: 13.18.41.4 GR14 (page 499) and 13.18.41.3 SR12c (page 494)
- Origin: already in 2023

### 130. Plus sign only at the ends, yet required after E

A plus or minus sign must be the leftmost or rightmost symbol of the PICTURE. In a floating-point picture the exponent must begin with a plus, which stands inside the string.

- One place: 13.18.41.3 SR25, page 496
- The other: 13.18.41.4 GR15b, page 499
- Origin: already in 2023

### 131. UTF-8 pictures treated under format 1 and excluded from it

The UTF-8 PICTURE has its own format 3, for which there is said to be no order of precedence. Yet the format 1 table has a row and a column for U, and the rules that define UTF-8 items stand under the heading of format 1, whose list of categories does not include UTF-8.

- One place: 13.18.41.4 GR12 and GR13 under FORMAT 1 (page 498); Table 11 (page 511)
- The other: 13.18.41.6 FORMAT 3 (page 512); 13.18.41.4 GR3 (page 497-498)
- Origin: new in this draft

### 132. SAME AS rule for a group inside a group can never apply

SAME AS may name only an elementary item or a level 1 group. One general rule covers the case that the item named is a group lying inside another group with GROUP-USAGE. A level 1 group lies inside nothing.

- One place: 13.18.50.4 GR4, page 533
- The other: 13.18.50.3 SR7, page 532
- Origin: already in 2023

### 133. SUM rule speaks of ROUNDED in the SOURCE clause

The SUM clause has its own ROUNDED phrase. The rule on rounding the sum counter asks instead whether ROUNDED is specified in the SOURCE clause, although in an entry with SUM the counter itself is the source.

- One place: 13.18.55.4 GR4, page 543
- The other: 13.18.55.2 format and 13.18.55.3 SR3, page 541
- Origin: already in 2023

### 134. TYPE clause note says VALUE is forbidden below a group with VALUE; it is allowed

A note in the TYPE clause says that syntax rule 15 of the VALUE clause prevents VALUE in elementary items when the containing group has one. Rule 15 is about the screen section, and the VALUE clause now provides for exactly that nesting.

- One place: 13.18.58.4 GR3 NOTE, page 550
- The other: 13.18.64.4 GR5c and NOTE 1, page 576; 13.18.64.3 SR13 and SR15, page 573
- Origin: the 2023 text was changed here

### 135. Unchecked fatal exception: undefined, or defined and documented by the implementor

The general rule and the list of undefined elements call the outcome undefined. The subclause on fatal conditions and the list of implementor-defined elements say that the implementor decides it and must document it.

- One place: 14.6.13.1.1 first paragraph, page 602; A.2 item 12, page 1045
- The other: 14.6.13.1.3 first list, item 3, page 604; A.1 item 71, page 1030
- Origin: the 2023 text was changed here

### 136. EC-ALL-FATAL is "set", though only level-3 names have an indicator to set

One paragraph says that EC-ALL-FATAL is itself set whenever a fatal event is detected. The paragraph before it says that only names of the lowest level have a status indicator that can be set, and keeps EC-ALL-FATAL out of the levels. The table then gives it level 2.

- One place: 14.6.13.1.1 EC-ALL-FATAL paragraph, page 603
- The other: 14.6.13.1.1 hierarchy paragraph, page 603; Table 14, page 608
- Origin: new in this draft

### 137. STOP is said to raise an exception object, but has no RAISING phrase

The definition of an exception object says that it can be raised by a STOP statement that names the object in a RAISING phrase. The format of STOP has no such phrase.

- One place: 14.6.13.1.1 first paragraph, page 602
- The other: 14.9.45.2, page 834
- Origin: already in 2023

### 138. Invalid JSON raises EC-INVALID-JSON in the statement, EC-JSON-INVALID in the table

JSON PARSE says that invalid text raises EC-INVALID-JSON. The table of exception-names has no such name; it has EC-JSON-INVALID for the same case, and no rule raises that one.

- One place: 14.9.25.4 GR1, page 722
- The other: 14.6.13.1.6 Table 14, page 611; E.3.2 item 4, page 1286
- Origin: new in this draft

### 139. Exception table lacks EC-JSON-IMP and EC-MODE-IMP, which the text creates

The text says that the suffix -IMP is added to all level-2 exception names except two, to give the implementor names of his own. The table lists such a name for the older level-2 names but not for the two new ones, EC-JSON and EC-MODE.

- One place: 14.6.13.1.1 paragraph on implementor-defined names, page 603; A.1 item 101, page 1033
- The other: 14.6.13.1.6 Table 14, page 611 and 612
- Origin: new in this draft

### 140. EC-ALL-FATAL procedures: run by the USE rules, never selected by the fatal-exception rules

The rules for fatal exceptions run a USE or WHEN procedure only if it names the condition itself or a higher name in the same hierarchy. EC-ALL-FATAL is expressly kept out of the hierarchy, so it would never qualify. The USE statement and the tutorial say that its procedure is executed.

- One place: 14.6.13.1.3 items 4 and 5, page 605, with 14.6.13.1.1, page 603
- The other: USE statement GR3g, page 854; D.16.4, page 1181
- Origin: new in this draft

### 141. Null data in groups of one strong type: statement fails, or MOVE and comparison work

The rule on incompatible data makes any statement unsuccessful when a sending operand contains a null item, with three exceptions. Neither the MOVE between groups of the same strong type nor their comparison for equality is among them, though both statements define the result for nulls.

- One place: 14.6.13.2 rule 2, page 616
- The other: 14.9.28.4 GR4, page 737, and GR11, page 742; 8.8.4.2.13 last paragraph, page 236
- Origin: new in this draft

### 142. Note names the wrong CALL format for compile-time parameter checks

The note says that parameters are checked at compile time for the program format of CALL. The syntax rule that demands the check stands under the other format, the program-prototype format; the program format has no such syntax rule.

- One place: 14.8.1 NOTE 1, page 626
- The other: 14.9.4.3 SR26 under FORMAT 2, page 650
- Origin: already in 2023

### 143. Overlapping screen items: display undefined by the rule, defined by its note

The rule for DISPLAY says that the display is undefined where screen items overlap. The note directly below says that the common positions show the second item.

- One place: 14.9.11.4 GR14, page 671
- The other: 14.9.11.4 GR14 NOTE, page 671
- Origin: new in this draft

### 144. INITIALIZE to VALUE sends NULL to a nullable item with MOVE, where NULL is barred

For a nullable numeric or character item the VALUE phrase sends NULL. The implicit statement for such an item is SET only if the NULLABLE phrase is written; otherwise it is MOVE. NULL may not be used in a MOVE statement.

- One place: 14.9.20.4 GR4, page 698, and GR6a3, page 699
- The other: 8.4.3.4.3 SR1, page 173
- Origin: new in this draft

### 145. INSPECT: the counter may not be nullable, yet a rule handles a null counter

A syntax rule says that the tally counter and the other operands after the inspected item shall not be nullable. A general rule says what happens at run time when the counter is null, which can then never be the case.

- One place: 14.9.22.3 SR1, page 703
- The other: 14.9.22.4 GR11, page 708
- Origin: new in this draft

### 146. A note shows INSPECT applied to a literal

The note illustrates BACKWARD with a statement that inspects a quoted literal. The format allows only an identifier there, so the statement shown is not valid COBOL. What the note teaches about direction is not affected.

- One place: 14.9.22.4 NOTE 1, page 705
- The other: 14.9.22.2 all formats, page 702
- Origin: already in 2023

### 147. INVOKE says its object reference always names an instance object

The general rule says the object reference in INVOKE identifies an instance object. The syntax rules let it be a reference described with FACTORY, or SELF in a factory method, and then it identifies the factory object. The intent is plain.

- One place: 14.9.23.4 GR2, page 714
- The other: 14.9.23.3 SR4a, c, f, h, page 711
- Origin: already in 2023

### 148. Annex D calls JSON value types implementor-defined; a table fixes them

A normative table fixes which COBOL classes become JSON strings, numbers or true and false. Annex D says the types generated are up to the implementor.

- One place: 14.9.24.4 GR11e and Table 17, page 718
- The other: D.37.3, page 1269
- Origin: new in this draft

### 149. JSON PARSE examples called successful contain keys that match no item

Annex D parses text with the key full.name into an item FULL-NAME, without a NAME phrase, and calls it successful. By the matching rules that key matches nothing, and an extra key makes the statement fail.

- One place: 14.9.25.4 GR2b1 and GR2b4, page 723
- The other: D.37.8 and D.37.9, from page 1274
- Origin: new in this draft

### 150. Annex A.1 omits an implementor-defined item of JSON PARSE

The rules leave the digits of numbers read by JSON PARSE to the implementor. The annex that lists the implementor-defined elements has entries for JSON GENERATE only.

- One place: 14.9.25.4 GR2c6f, page 725
- The other: A.1 lead, page 1024, and items 112 and 113, page 1034
- Origin: new in this draft

### 151. SORT and MERGE look for CONTAINS NULLABLE DATA in the wrong entry

SORT and MERGE test whether the file description contains CONTAINS NULLABLE DATA. The clause belongs to the SELECT entry, and no file description format has it. Taken literally the tests never succeed.

- One place: 14.9.27.3 SR4, page 728; 14.9.27.4 GR7b and GR12b; 14.9.43.3 SR5, page 820
- The other: 12.4.5.7, page 369; 13.4.6.2 and 13.4.6.3 SR5, page 395; RELEASE SR5, page 777
- Origin: new in this draft

### 152. MOVE between equal usages: unchanged, or aligned and truncated

If sender and receiver have the same usage, the data is transferred without change and the rule on decimal alignment and sign does not apply. Two DISPLAY items of different sizes have the same usage. They still need alignment, filling or truncation.

- One place: 14.9.28.4 GR7c and the lead of GR7d, page 739
- The other: 14.9.28.4 GR7a, page 738; 14.6.8.2, page 597
- Origin: already in 2023

### 153. PERFORM VARYING: inner variable after the loop, rule against note

By the rule the inner variable is reset to its start value before the last test of the outer condition. The note says that after a loop that ran it still has the value of the last execution.

- One place: 14.9.31.4 GR13e2a, page 760
- The other: 14.9.31.4 NOTE 7, page 761
- Origin: already in 2023

### 154. EC-RANGE-PERFORM-VARYING: value not positive, or negative

The rule raises the condition when an index would start from a value that is not positive, so also for zero. The exception table describes it as a negative setting.

- One place: 14.9.31.4 GR3, page 757
- The other: Table 14, page 613
- Origin: already in 2023

### 155. Indexed READ NEXT is told to return the record just read

After a successful READ, the next record is the first whose key is greater than or equal to the current key. That is the record just read, so a sequential read would never advance. The last sentence of the same rule, and the rules for other files, say greater than.

- One place: 14.9.33.4 GR23 indexed e1 and e2, page 770
- The other: 14.9.33.4 GR23 indexed e3, page 770; g
- Origin: already in 2023

### 156. Sequential READ rules depend on a KEY phrase the sequential format lacks

A general rule for the sequential READ says what happens when the KEY phrase is written. The KEY phrase exists only in the random READ format, and GR20 makes every READ with NEXT or PREVIOUS a sequential one. The condition can never be true.

- One place: 14.9.33.4 GR23 indexed file, b (FORMAT 1), page 770
- The other: 14.9.33.2 formats 1 and 2, page 765
- Origin: already in 2023

### 157. RECEIVE examples omit the length item that the format requires

The RECEIVE format requires two items after GIVING: the message area and a length item. Both server examples in Annex D give only the message area, so they are not valid source.

- One place: 14.9.34.2, page 775
- The other: D.6.6 server examples, page 1141
- Origin: already in 2023

### 158. RECEIVE rejects the message tag of a server, so no reply can arrive

A program that sent a request holds a tag that identifies the server, and uses it in RECEIVE to get the reply. The RECEIVE rule says a non-null tag that does not identify a requestor makes the statement fail. Taken as written, every reply is refused.

- One place: 14.9.34.4 GR1b, tag check, page 776
- The other: 14.9.41.4 GR7; 14.9.34.1, page 801
- Origin: already in 2023

### 159. SEND requires END-SEND, but every SEND shown is without it

Both SEND formats print END-SEND without brackets, so it must be written. All SEND statements in Annex D.6.6 and the implicit SEND statements of run unit termination end without it.

- One place: 14.9.41.2 formats 1 and 2, page 799
- The other: D.6.6; also 14.6.11 rule 7, page 1140
- Origin: already in 2023

### 160. SORT USING ends reading at the end of the sort file, not the input

The actions of USING are defined for each input file, file-name-2. Items b and c then end the reading when file-name-1, the sort file, reaches its end, and close file-name-1.

- One place: 14.9.43.4 GR12b, GR12c, page 825
- The other: 14.9.43.4 GR12 lead; MERGE GR7b, page 825
- Origin: already in 2023

### 161. A file locked by LOCK: record operation conflict or file sharing conflict

The overview of I-O status says that failure because another connector has locked the file is a file sharing conflict, and that a record operation conflict is for a locked record. READ, DELETE and START say that a file locked by LOCK causes the record operation conflict.

- One place: 14.9.44.4 GR7 (START); WRITE GR16 similar, page 830
- The other: 9.1.13.1 (and 9.1.13.8 rule 1), page 271
- Origin: new in this draft

### 162. STRING into a UTF-8 item: figurative constant can only be display or national

A figurative constant in STRING takes the usage of the receiving item, "either display or national". The operands may now also be of usage UTF-8, and then neither alternative applies.

- One place: 14.9.46.4 GR2, page 836
- The other: 14.9.46.3 SR1, page 835
- Origin: new in this draft

### 163. SUBTRACT CORRESPONDING formula has its operands reversed

The text subtracts the items of the first group from those of the second. The formula for standard arithmetic is operand-1 minus operand-2, with operand-1 from the first group. It gives the result with the opposite sign.

- One place: 14.9.47.4 GR3, second part, page 841
- The other: 14.9.47.4 GR3, first part; GR5, page 841
- Origin: already in 2023

### 164. UTF-8 arguments and results are missing from the table of functions

The table of functions says that its columns define the argument types and the function type. It has no code for UTF-8, while the rules of DISPLAY-OF, NATIONAL-OF, NUMVAL and CONVERT now accept or return UTF-8.

- One place: 15.6 and Table 25, page 885
- The other: 15.27.3 AR1; 15.68.3 AR1; 15.69.3 AR1; 15.20.1, page 921
- Origin: new in this draft

### 165. METHOD, PHYSICAL and COBOL are keywords but in no word list

Keywords are by definition reserved words or context-sensitive words. The formats print METHOD (END METHOD), PHYSICAL (LENGTH and BYTE-LENGTH) and COBOL (ENTRY-CONVENTION) as keywords, but neither list contains them.

- One place: 15.51.2 and 15.14.2; 10.7.2; 11.9.7.2, page 952
- The other: 8.9 and 8.10, page 252
- Origin: already in 2023

### 166. TEST-FORMATTED-DATETIME example passes a date format in lowercase

The example passes the format "yyyymmdd". The rules for date formats require uppercase Y, M and D; lowercase letters are used for time formats and week numbers. By the rules the argument of the example is not a date format.

- One place: 15.94.4 NOTE, page 1006
- The other: 15.3.1.2, page 878; 15.94.3 AR2, page 1006
- Origin: already in 2023

### 167. TRIM: a literal as first argument

The argument rule requires argument-1 to be a data item. The note of the same function and almost every example in Annex D pass a literal. A literal is not a data item by the definition in clause 3.

- One place: 15.98.3 AR1, page 1013
- The other: 15.98.4 NOTE, page 1014; D.7.3, page 1146-1147
- Origin: already in 2023

### 168. COBOL-WORDS RESERVE: several words announced, one allowed

The foreword says that several words can be given in RESERVE and in UNDEFINE. The general format gives RESERVE exactly one literal; only UNDEFINE repeats its literal.

- One place: Foreword, list of main changes, page 27
- The other: 7.3.10.2, page 95
- Origin: new in this draft

### 169. ASSIGN USING rules: optional item and required item

Annex A.1 lists the meaning and rules of the USING phrase of ASSIGN twice, both times for general rule 4 of the file control entry. Item 10 says that defining them is optional, item 74 says that it is required.

- One place: A.1 item 10, page 1025
- The other: A.1 item 74, page 1031
- Origin: already in 2023

### 170. Edition of ISO/IEC 14651: 2011 in the list, 2020 in the rule

Annex A.1 makes the item depend on an ordering table built by the 2011 edition of ISO/IEC 14651. The rule it cites, and every other dated mention in the draft, require the 2020 edition.

- One place: A.1 item 42, page 1028
- The other: 12.3.7.4 GR17, page 349; clause 2
- Origin: already in 2023

### 171. Overlapping operands: undefined in the list, implementor-defined in the rule

The rule now says that a statement whose sending and receiving operands overlap has an implementor-defined result, which must be documented. The list of undefined elements still says that the result of the same cases is undefined. The draft itself announces that the condition was changed from undefined to implementor-defined.

- One place: A.2 item 39, page 1048
- The other: 14.6.10 rule 1 and last paragraph, page 600; A.1 item 141, page 1036; E.3.3 item 11, page 1287
- Origin: new in this draft

### 172. READ of a short record: rest of the record area undefined or spaces

The list of undefined elements says that the record area behind a record shorter than the minimum is undefined, for any file. The READ rules say so for record sequential files only; for a line sequential file they require the area to be padded with spaces. The item also cites a rule on another subject.

- One place: A.2 item 46, page 1048
- The other: 14.9.33.4 GR15, page 768, and GR16, page 769
- Origin: already in 2023

### 173. End of a declarative without a next statement: undefined or abnormal termination

When a declarative for a fatal exception reaches its last statement and nothing follows, the rule says that the run unit is terminated abnormally. The list of undefined elements describes the same situation in nearly the same words and says that the flow of control is undefined.

- One place: A.2 item 11, page 1045
- The other: 14.6.3, page 595; 14.6.13.1.3 rule 5, page 605
- Origin: already in 2023

### 174. ALLOCATE of a based item: the list forgets the INITIALIZE option

The list says that storage allocated for a named based item without INITIALIZED has undefined content, apart from objects and pointers. The ALLOCATE rule gives it the fill character when the OPTIONS paragraph has an INITIALIZE clause.

- One place: A.2 item 2, page 1044
- The other: 14.9.3.4 GR9, page 646
- Origin: already in 2023

### 175. Initial value of a message-tag item: undefined or null

Without a VALUE clause, the list calls the initial value of every item undefined except object references and pointers. The VALUE rule also initializes message tags to null.

- One place: A.2 item 20, page 1046
- The other: 13.18.64.4 GR5, page 576
- Origin: already in 2023

### 176. VALIDATE and STANDARD-BINARY: obsolete and at the same time only under investigation

The draft lists the same two features as obsolete and as elements under further investigation, although it describes the second group as unlike obsolete features. For VALIDATE it says in one place that nobody showed interest and in the other that some providers did.

- One place: F.2, items on STANDARD-BINARY and VALIDATE (printed under a heading F.3), page 1290
- The other: F.4 items 1 and 2, page 1291
- Origin: new in this draft

### 177. Sample program: RETRY after KEY in READ

The sample reads a file with the KEY phrase first and the RETRY phrase after it. The format of the random READ has the retry phrase before the KEY phrase, and phrases must be written in the order of the format.

- One place: D.2.5, page 1107
- The other: 14.9.33.2 format 2, page 765; 5.2.1, page 58 (sequence of the format is binding)
- Origin: already in 2023

### 178. Rollback without a commit: start of the program or of the run unit

Annex D says that a rollback without an earlier commit restores the state at the beginning of the program. The rules say the beginning of the run unit. The two differ when a called program does the rollback.

- One place: D.2.5, page 1102
- The other: 9.1.19.4, page 281; also 9.1.19.1, page 280
- Origin: already in 2023

### 179. PROPERTY on a group: only elementary items, or groups too

The general rule applies a PROPERTY clause on a group to every group and elementary item in it. The list of changes says it applies to every elementary item. For a group inside the group they answer differently whether it becomes a property.

- One place: E.3.3 item 12, page 1287
- The other: 13.18.43.4 GR1, page 518
- Origin: new in this draft

### 180. OCCURS example has INDEXED before the sort keys

The example writes INDEXED BY and then the ASCENDING and DESCENDING keys. The format has the keys first and INDEXED BY last, and phrases must be written in the order of the format.

- One place: D.3.6.1, page 1116
- The other: 13.18.39.2 format 1, page 482; 5.2.1, page 58 (sequence of the format is binding)
- Origin: already in 2023

### 181. SEARCH ALL example tests only the second key

The table of the example is ordered by elem-item2 first and elem-item1 second, and the WHEN phrase tests only elem-item1. The SEARCH rule requires that all keys before a tested key be tested too, so the example is not valid.

- One place: D.3.6.1, page 1116
- The other: 14.9.40.3 SR11, page 794
- Origin: already in 2023

### 182. SORT of an inner table: subscript refused in the text, used in the example

The explanation says that the inner table cannot be subscripted in the SORT statement and that the current index of the outer table is used. The example that follows subscripts it, twice, and the SORT rule requires the subscript.

- One place: D.3.6.4, explanation, page 1117
- The other: D.3.6.4, code, page 1118; 14.9.43.3 SR15, page 821
- Origin: already in 2023

### 183. Dynamic table example has TO before CAPACITY

The example writes OCCURS DYNAMIC TO 10 CAPACITY IN child-count. The format has CAPACITY first and TO after it, and phrases must be written in the order of the format.

- One place: D.3.7, page 1118
- The other: 13.18.39.2 format 4, page 482; 5.2.1, page 58 (sequence of the format is binding)
- Origin: already in 2023

### 184. REDEFINES example redefines a redefinition, and a smaller item

Map-2 redefines Map-1, and Map-3 is then written as a redefinition of Map-2. The rule says that every further redefinition names the item that originally defined the area, here Map-1. Map-3 is also one byte longer than Map-2, which another rule forbids below level 01.

- One place: D.5, page 1121-1122
- The other: 13.18.45.3 SR7 and SR8, page 525
- Origin: already in 2023

### 185. Scope of a repeated name: a reference called impossible and then possible

Program C lies in B, and B in A; A and B declare the same name. Item 3 says that C cannot use the name if it is local in either A or B. Items 4 and 5 let C use it when it is global in one of them although it is local in the other.

- One place: D.6.3.6 item 3, page 1132
- The other: D.6.3.6 items 4 and 5, page 1132
- Origin: already in 2023

### 186. CONVERT example: wrong hexadecimal value for a two-bit value

The item has three bits and the value B"10", so it holds 100. Padded with zero bits it is hexadecimal 80. The example shows A0, which belongs to the value B"101".

- One place: D.7.1, page 1144
- The other: 15.20.4 RV4, page 910-911; 14.6.8.6, page 599
- Origin: the 2023 text was changed here

### 187. CONVERT from HEX: examples pass hexadecimal literals instead of digit strings

With source format HEX the argument is a string of hexadecimal digits that makes whole characters. The examples pass X"4" and X"45", which are hexadecimal literals and not digit strings. X"45" is the single character E, which is one digit and half a character.

- One place: D.7.1, page 1144
- The other: 15.20.3 AR4, page 909; 8.3.3.2 SR6
- Origin: the 2023 text was changed here

### 188. Table of CONVERT combinations lacks UTF-8

The annex has a table titled as the permitted combinations of source and destination formats, with four source formats. The format of the function and its rules also allow UTF-8 as source and as destination. By the table those combinations are not permitted.

- One place: D.7.1 Table A.2, page 1143
- The other: 15.20.2, page 908-909; 15.20.3 AR10, page 909; 15.20.4 RV7 and RV8, page 911
- Origin: new in this draft

### 189. MODE: type of the two counters in the result

The rule says that both counters in the returned group are binary integers. The annex says that they come back in the class of the input, as display or national digits. The layout of the returned group would differ.

- One place: D.7.2, page 1145
- The other: 15.66.4 RV2a and RV2b, page 970
- Origin: new in this draft

### 190. TRIM example with LEADING and TRAILING together

The annex writes LEADING and TRAILING in one reference and calls it equal to writing neither. The format allows at most one of the two words.

- One place: D.7.3, page 1146
- The other: 15.98.2, page 1013
- Origin: new in this draft

### 191. What makes up a type: two lists that differ

The rule and the annex contain the same sentence that the essential characteristics of a type are the clauses in a list. The rule's list has DYNAMIC LENGTH, NULLABLE and the pattern of OCCURS clauses; the annex's list has none of them.

- One place: D.8.1, page 1148
- The other: 8.5.3.1, page 209
- Origin: the 2023 text was changed here

### 192. Fourth of seven bits called the rightmost

The example tests position 4 of an item with seven bits and comments that it tests the rightmost bit. Positions are counted from the left, so the rightmost bit is number 7 and number 4 is the middle one.

- One place: D.10, comment, page 1156
- The other: D.10, code and declaration, page 1156; 8.4.3.3 (positions numbered from the left), page 173
- Origin: already in 2023

### 193. First item of a bit group: byte boundary or next bit

The annex says that the first bit item in any group, a bit group included, starts on a byte boundary. The rule puts a bit group that follows a bit item at the next bit, and its first item at the same position. The annex's own later example does the same.

- One place: D.10, page 1157
- The other: 8.5.1.6.3, page 197-198; D.10, page 1158
- Origin: already in 2023

### 194. CODE-SET placed in the file control entry

The annex says that the CODE-SET clause is specified in the file control entry. It belongs to the file description entry in the data division, and no format of the file control entry has it.

- One place: D.11.1, page 1160
- The other: 8.1.1, page 125; file description entry formats, from page 390
- Origin: already in 2023

### 195. Annex D still counts two classes of character data; the rules have UTF-8 too

The concepts annex says COBOL has two classes of character data, alphanumeric and national. The draft adds UTF-8 as a class and category of its own, with literals and data items. The count of two is no longer true.

- One place: D.11.3, page 1161
- The other: 8.3.3.6.1, page 152; also D.35, page 1263
- Origin: new in this draft

### 196. All COBOL-WORDS examples in Annex D omit the required quotation marks

The examples write the words of the directive bare. The format and syntax rule 3 require alphanumeric literals. Every example that names a word is therefore illegal.

- One place: D.12.2 to D.12.6, page 1164-1166
- The other: 7.3.10.2 and 7.3.10.3 SR3, page 95
- Origin: already in 2023

### 197. Annex D example puts a FOR phrase in the key-level COLLATING SEQUENCE clause

The example gives a collating sequence for named keys and adds FOR ALPHANUMERIC or FOR NATIONAL. The format for named keys has no FOR phrase; only the file-level format has it. The example fits neither format.

- One place: D.13.3.4, page 1169
- The other: 12.4.5.8.2 format 2, page 370
- Origin: already in 2023

### 198. Range "1" THROUGH "G" is said to include the digit 0

The example defines a range from "1" to "G" in the ISO/IEC 646 sequence. The text then says the range holds the digits 0 to 9. The digit 0 comes before 1 in that sequence and is outside the range.

- One place: D.13.4, explanation, page 1170
- The other: D.13.4, the VALUES clause of the same example, page 1170
- Origin: already in 2023

### 199. Annex D uses U as a currency symbol, which the draft now forbids

The annex shows a CURRENCY SIGN clause with the letter u as picture symbol and then uses U in a picture. The rules no longer allow U as a currency symbol, because U is now the picture symbol for UTF-8 data. The example is illegal in the draft.

- One place: D.14.2.3, page 1172
- The other: 12.3.7.3 SR28b, page 343
- Origin: new in this draft

### 200. Annex D declares an item USAGE DISPLAY with a national picture

The example of a class test declares its item with USAGE DISPLAY and a picture of N symbols. The USAGE rules allow only NATIONAL with such a picture. The declaration is illegal.

- One place: D.14.2.3, page 1172
- The other: 13.18.61.3 SR20, page 559
- Origin: already in 2023

### 201. Annex D saves a locale with a SET statement that fits no format

The example writes the word LOCALE before the pointer that is to receive the saved locale. The save-locale format has the pointer directly after SET. In the format that does begin with SET LOCALE, a pointer cannot stand in that place.

- One place: D.14.3.2.2, page 1174
- The other: 14.9.42.2 formats 11 and 12, page 804
- Origin: already in 2023

### 202. Annex D has some input-output exceptions checked by default, the rules none

The annex says exception checking starts switched off except for some input-output exceptions. The rules say that checking is off by default for every exception condition, and that the default TURN directive switches all of them off.

- One place: D.16.4, page 1181
- The other: 14.6.13.1.1, page 604; 7.3.26.4 GR1, page 123
- Origin: already in 2023

### 203. ON SIZE ERROR: the annex says it disables EC-SIZE, the rule says it enables it

The annex says that a SIZE ERROR phrase stops the EC-SIZE exception from being raised for that statement. The rule now says that the phrase works as if checking for EC-SIZE were switched on for the statement, and then describes what happens once EC-SIZE is raised. FUNCTION EXCEPTION-STATUS would show the difference.

- One place: D.16.4, two paragraphs, page 1181
- The other: 14.7.5, page 619-620
- Origin: the 2023 text was changed here

### 204. Annex D writes RAISE with an exception-name but without the word EXCEPTION

The annex shows RAISE followed directly by an exception-name. The format requires the word EXCEPTION before an exception-name. Without it the operand can only be an object reference.

- One place: D.16.4, page 1181
- The other: 14.9.32.2, page 763
- Origin: already in 2023

### 205. Default INTERMEDIATE ROUNDING: the annex says truncation, the rules say nearest

The annex says that without an INTERMEDIATE ROUNDING clause intermediate results are truncated. The clause itself implies rounding to nearest-even for standard-binary arithmetic and to nearest-away-from-zero for standard-decimal arithmetic. The last digit of an intermediate result can differ.

- One place: D.18.2, page 1186
- The other: 11.9.11.2 GR2a and GR3a, page 325
- Origin: already in 2023

### 206. Method overloading example passes an alphanumeric parameter BY VALUE

The example method receives a 20-character alphanumeric item by value and is invoked with a character literal. The rules allow only numeric, message-tag, object and pointer items by value, and only a numeric literal for such a parameter. The method the text says is chosen cannot be written.

- One place: D.20.5.4.3, page 1209
- The other: 14.2.2 SR2 (procedure division header), page 583; 14.9.23.3 SR16, page 713
- Origin: already in 2023

### 207. Report writer examples put STEP before OCCURS

Three examples write the STEP phrase ahead of the OCCURS clause. In the format STEP is the last phrase inside OCCURS. The COLUMN clause that precedes it has no STEP phrase either.

- One place: D.21.6.3 and D.21.7, page 1224-1225
- The other: 13.18.39.2 format 3, page 482
- Origin: already in 2023

### 208. Totaling example prints two items over each other in one report line

The monthly total line has four totals from column 1 and later a cumulative total that also starts in column 1. The rules forbid overlapping items, and columns out of ascending order, unless each item has its own PRESENT WHEN clause. The example has none.

- One place: D.21.7, page 1225-1226
- The other: 13.18.14.3 SR7 and SR8a, page 437
- Origin: already in 2023

### 209. VALIDATE example has an elementary FILLER without a PICTURE clause

The example redefines a name field with a FILLER that has no picture and no subordinate items, only a level 88. An elementary item needs a PICTURE clause unless its own VALUE clause supplies a literal. The entry is illegal.

- One place: D.23.8.2, page 1231
- The other: 13.16.3 SR8 and SR9, page 414
- Origin: already in 2023

### 210. Editing example shows a blank where the picture symbol 9 must give a digit

The annex edits -123.45 with a picture that has four 9s before the point and shows a blank in the first of these positions. Each 9 holds a digit from 0 to 9, and only zero-suppression or floating symbols replace a leading zero. The result is (0123.45).

- One place: D.25, first example, page 1238
- The other: 13.18.41.4, symbol 9 of format 1, page 501; 13.18.41.5 rule 7, page 508
- Origin: already in 2023

### 211. INSPECT BACKWARD table shows results its statements cannot give

The table shows a final value with a Z, although the statements only write X, Y and V. Two of the counts also differ from what the rules give.

- One place: D.26 example 5, first table, page 1241
- The other: 14.9.22.4 GR8, GR9, GR12b and GR17c, page 706-709
- Origin: already in 2023

### 212. INSPECT FUNCTION REVERSE table does not match its statements

The second table counts no AB before BC in two rows where the reversed text contains one AB and no BC. Its final values are not reversed although the statements store the reversed text, and two of them contain a Z that nothing writes.

- One place: D.26 example 5, second table, page 1241
- The other: 14.9.22.4 GR8, GR9b, GR12a and GR17, page 706-709
- Origin: already in 2023

### 213. Annex D describes a LOCALE-DAY function that the standard does not have

The annex has a subclause for a function LOCALE-DAY and describes its arguments and result. The list of intrinsic function names and the clause that defines the functions do not have it.

- One place: D.32.4.3, page 1255
- The other: 8.11, page 260; clause 15
- Origin: already in 2023

### 214. Week date shown for 15 February 1995 is one week too early

The table gives week 6 for Wednesday 15 February 1995. By the week numbering the standard uses, that day is in week 7.

- One place: D.32.5.2, date table, page 1256
- The other: 15.3.1.7, page 879; the date named in D.32.5.2, page 1256
- Origin: already in 2023

### 215. Combined basic date-time format: only local time, or any basic time format

The annex says a combined basic format has a basic local time format after the T. The rule allows any basic time format, and its example has a UTC offset. The annex's own later examples use an offset too.

- One place: D.32.5.2, page 1257
- The other: 15.3.3.7, page 882
- Origin: already in 2023

### 216. FORMATTED-TIME: the offset argument is required, or defaults to zero

The annex says the third argument is required when the format is a UTC or an offset format. The argument rules say that when it is left out in that case, zero is used.

- One place: D.32.5.6, page 1258
- The other: 15.42.3 AR6, page 941
- Origin: already in 2023

### 217. Annex D gives Eastern Standard Time a positive offset from UTC

For FORMATTED-TIME and FORMATTED-DATETIME the annex passes +300 minutes for Eastern Standard Time and shows a result with +0500. Elsewhere in the same clause the same time is shown with -0500. The offset is copied unchanged into the result, so the sign matters.

- One place: D.32.5.6 to D.32.5.9, page 1258
- The other: D.32.5.2 and D.32.5.3, page 1256-1257; 15.3.3.6.1, page 881; 15.42.4 RV3, page 942
- Origin: already in 2023

### 218. Annex D offers SET NEAREST-TO-ZERO for numeric-edited items, without the word CONTENT

The annex offers a SET statement to give any numeric or numeric-edited item its smallest nonzero value, and leaves out the word CONTENT. The format requires that word, and the rule allows only a numeric item.

- One place: D.33, page 1260
- The other: 14.9.42.2 format 15, page 805; 14.9.42.3 SR31, page 810
- Origin: already in 2023

### 219. IN-ARITHMETIC-RANGE test: any numeric-edited item, or only category numeric

The annex says the test works for numeric and numeric-edited items. The syntax rule of the class condition requires an item whose category is numeric. A test on an edited item is legal by one and illegal by the other.

- One place: D.33, page 1260
- The other: 8.8.4.4.3 SR6, page 240
- Origin: already in 2023

### 220. LOWEST-ALGEBRAIC of an unsigned item: zero, or like SMALLEST-ALGEBRAIC

The clause first says the function always returns zero for an unsigned item. Its last paragraph says that for an unsigned fixed-point item it is equivalent to SMALLEST-ALGEBRAIC, which returns the smallest nonzero step.

- One place: D.33, first paragraph, page 1260
- The other: D.33, last paragraph, page 1261; 15.85.1, page 994
- Origin: already in 2023

### 221. JSON GENERATE examples use a receiver too small for the result shown

Two examples generate JSON into a 100-character item and show the text it holds. That text needs at least 104 and 106 characters even with all optional spaces removed. By the rule a receiver that is too small makes the statement fail.

- One place: D.37.3, PERSON and BASKET, page 1268-1269
- The other: 14.9.24.4 GR2, page 717
- Origin: new in this draft
