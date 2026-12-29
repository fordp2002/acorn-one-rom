10 REM Scope trigger for a second processor's bad reads. Uses the user port
20 REM PB1 goes high 2 us before each read. PB0 pulses just after a marked one
30 REM First *CONFIGURE NOTUBE and press Ctrl-Break. Escape stops it
40 I%=0:REM 0 for the external Tube, 16 for the internal one
50 A%=&5D1C:REM where the read is: a bad place. &6B6B is a good one
55 M%=1:REM mark 1 for wrong bytes, 0 for right ones
60 IF HIMEM>&8000 PRINT"Type *CONFIGURE NOTUBE, then Ctrl-Break":END
70 DIM C% 300,B% 64,E% 64
80 FOR P=0 TO 2 STEP 2:P%=C%
90 [OPT P
100 .go PHP:SEI:LDA &FE34:PHA:AND #&EF:ORA #I%:STA &FE34
110 LDA #&E0:STA &FEE0:LDX #8:LDY #0
120 .h DEY:BNE h:DEX:BNE h
130 LDA #&60:STA &FEE0:LDX #20
140 .w DEY:BNE w:DEX:BNE w
150 .next LDA #20:STA &71:LDY #0
160 .poll LDA &FEE0:BMI got:DEY:BNE poll:DEC &71:BNE poll:BRA done
170 .got JSR &6B66
180 STA B%,X:LDY &73:BEQ fine:CMP E%,X:BNE bad
185 CPX &75:BNE fine:LDA #1:BRA mark
190 .fine INX:CPX #64:BNE next:BRA done
200 .bad NOP:NOP:NOP:LDA &76
205 .mark STA &FE60:STZ &FE60:BEQ done:INC &74
210 .done STX &72:LDA #&E0:STA &FEE0:LDA #&1F:STA &FEE0
220 PLA:STA &FE34:PLP:RTS
230 ]:NEXT
240 ?&FE60=0:?&FE62=3
250 PROCstub(&6B6B):?&73=0:?&74=0:CALL go:FOR J%=0 TO 63:E%?J%=B%?J%:NEXT
260 PRINT"Message: ";:FOR J%=0 TO ?&72-1:IF E%?J%>31 PRINTCHR$(E%?J%);
270 NEXT:PRINT:PROCstub(A%):?&73=1:?&75=255:?&76=M%:R%=0:W%=0
280 PRINT"Reading at &";~A%;". Escape stops it"
290 ON ERROR ?&FE62=0:PRINT'"Stopped":END
300 REPEAT ?&74=0:IF M%=0 ?&75=1+R%MOD30
305 CALL go:R%=R%+1:IF ?&74 W%=W%+1
310 IF R%MOD20=0 PRINTCHR$13;W%;" marked in ";R%;" messages  ";
320 UNTIL FALSE
330 DEF PROCstub(S%):LOCAL Z%
340 Z%=S%-5:!Z%=&608D02A9:Z%?4=&FE:S%!0=&9CFEE1AD:S%!4=&60FE60
350 got?1=Z%MOD256:got?2=Z%DIV256:ENDPROC
