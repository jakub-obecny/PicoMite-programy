' LABOR.BAS - matematicka laborator pro MMBasic DOS 5.05
OPTION EXPLICIT
OPTION DEFAULT INTEGER

DIM choice$
DIM logfile$ = "labor_historie.txt"
DIM col

DO
  CLS
  PRINT "=== MATEMATICKA LABORATOR ==="
  PRINT " 1  Fibonacci (presne)     6  Prvocisla (Eratosthenes)"
  PRINT " 2  Pi - cislice           7  Collatzova hypoteza"
  PRINT " 3  Pi - porovnani metod   8  Hanojske veze"
  PRINT " 4  Cislo e - cislice      9  Dokonala cisla"
  PRINT " 5  Faktorial (presne)    10  Odmocnina (Newton)"
  PRINT "11  Historie             12  Smazat historii"
  PRINT " 0  Konec"
  PRINT
  LINE INPUT "Volba: ", choice$
  IF choice$ = "0" THEN EXIT DO
  PRINT
  IF VAL(choice$) >= 1 AND VAL(choice$) <= 10 THEN
    OPEN logfile$ FOR APPEND AS #1
    PRINT #1, "--- "; DATE$; " "; TIME$; "  volba "; choice$; " ---"
  ENDIF
  SELECT CASE choice$
    CASE "1" : Fibonacci
    CASE "2" : PiDigits
    CASE "3" : PiMethods
    CASE "4" : EDigits
    CASE "5" : BigFact
    CASE "6" : Primes
    CASE "7" : Collatz
    CASE "8" : Hanoi
    CASE "9" : Perfect
    CASE "10" : Newton
    CASE "11" : ShowLog
    CASE "12"
      OPEN logfile$ FOR OUTPUT AS #1 : CLOSE #1
      PRINT "Historie smazana"
    CASE ELSE : PRINT "Neznama volba"
  END SELECT
  IF VAL(choice$) >= 1 AND VAL(choice$) <= 10 THEN CLOSE #1
  PRINT
  LINE INPUT "-- Enter --", choice$
LOOP
END

FUNCTION Ask(prompt$, lo, hi)
  LOCAL in$
  LOCAL FLOAT num
  DO
    PRINT prompt$; " ("; STR$(lo); " az "; STR$(hi); ")";
    LINE INPUT ": ", in$
    num = VAL(in$)
    IF (num <> 0 OR in$ = "0") AND num >= lo AND num <= hi AND num = INT(num) THEN EXIT DO
    PRINT "Neplatny vstup"
  LOOP
  Ask = num
END FUNCTION

' vypis na obrazovku i do logu, dlouhe radky zalamuje
SUB W(txt$)
  IF col + LEN(txt$) > 100 THEN EndLine
  PRINT txt$;
  PRINT #1, txt$;
  col = col + LEN(txt$)
END SUB

SUB EndLine
  PRINT
  PRINT #1, ""
  col = 0
END SUB

SUB Say(txt$)
  W txt$
  EndLine
END SUB

SUB ShowLog
  LOCAL row$, key$
  LOCAL shown
  OPEN logfile$ FOR APPEND AS #1 : CLOSE #1
  OPEN logfile$ FOR INPUT AS #1
  DO WHILE NOT EOF(#1)
    LINE INPUT #1, row$
    PRINT row$
    shown = shown + 1
    IF shown MOD 20 = 0 THEN
      LINE INPUT "-- Enter = dal, q = zpet: ", key$
      IF key$ = "q" THEN EXIT DO
    ENDIF
  LOOP
  CLOSE #1
END SUB

' velka cisla: v kazdem prvku 4 cislice, od nejnizsich
SUB PrintBig(num(), size)
  LOCAL idx
  W STR$(num(size - 1))
  FOR idx = size - 2 TO 0 STEP -1
    W STR$(num(idx), 4, 0, "0")
  NEXT idx
  EndLine
  Say "Pocet cislic: " + STR$((size - 1) * 4 + LEN(STR$(num(size - 1))))
END SUB

SUB Fibonacci
  LOCAL n1(600), n2(600)
  LOCAL nn, idx, slot, carry, total, size = 1
  nn = Ask("Kolikaty clen", 0, 10000)
  n2(0) = 1
  FOR idx = 1 TO nn
    carry = 0
    FOR slot = 0 TO size
      total = n1(slot) + n2(slot) + carry
      n1(slot) = n2(slot)
      n2(slot) = total MOD 10000
      carry = total \ 10000
    NEXT slot
    IF n2(size) > 0 THEN size = size + 1
  NEXT idx
  ' n1 = F(nn), muze mit o jeden blok mene nez n2
  DO WHILE size > 1
    IF n1(size - 1) <> 0 THEN EXIT DO
    size = size - 1
  LOOP
  W "F(" + STR$(nn) + ") = "
  PrintBig n1(), size
END SUB

SUB BigFact
  LOCAL num(2400)
  LOCAL nn, idx, slot, carry, total, size = 1
  nn = Ask("n", 0, 3000)
  num(0) = 1
  FOR idx = 2 TO nn
    carry = 0
    FOR slot = 0 TO size - 1
      total = num(slot) * idx + carry
      num(slot) = total MOD 10000
      carry = total \ 10000
    NEXT slot
    DO WHILE carry > 0
      num(size) = carry MOD 10000
      carry = carry \ 10000
      size = size + 1
    LOOP
  NEXT idx
  W STR$(nn) + "! = "
  PrintBig num(), size
END SUB

SUB PiDigits
  LOCAL digits, cc, bb, dd, gg, keep, idx
  digits = Ask("Pocet cislic", 4, 9000)
  cc = ((digits + 3) \ 4) * 14
  LOCAL arr(cc)
  FOR idx = 0 TO cc - 1
    arr(idx) = 2000
  NEXT idx
  DO WHILE cc > 0
    dd = 0
    gg = cc * 2
    bb = cc
    DO
      dd = dd + arr(bb) * 10000
      gg = gg - 1
      arr(bb) = dd MOD gg
      dd = dd \ gg
      gg = gg - 1
      bb = bb - 1
      IF bb = 0 THEN EXIT DO
      dd = dd * bb
    LOOP
    W STR$(keep + dd \ 10000, 4, 0, "0") + " "
    keep = dd MOD 10000
    cc = cc - 14
  LOOP
  EndLine
  Say "(prvni cislice 3 je pred desetinnou carkou)"
END SUB

SUB EDigits
  LOCAL digits, mm, idx, slot, carry, total
  digits = Ask("Pocet desetinnych mist", 1, 5000)
  mm = digits + 10
  LOCAL arr(mm)
  FOR idx = 2 TO mm
    arr(idx) = 1
  NEXT idx
  W "2."
  FOR idx = 1 TO digits
    carry = 0
    FOR slot = mm TO 2 STEP -1
      total = arr(slot) * 10 + carry
      arr(slot) = total MOD slot
      carry = total \ slot
    NEXT slot
    W STR$(carry)
  NEXT idx
  EndLine
END SUB

SUB PiMethods
  LOCAL nn, idx, hits
  LOCAL FLOAT leib, nila, sgnv, px, py, base
  nn = Ask("Pocet kroku", 10, 10000000)
  RANDOMIZE TIMER + VAL(RIGHT$(TIME$, 2)) * 1000
  sgnv = 1
  nila = 3
  FOR idx = 1 TO nn
    leib = leib + sgnv * 4 / (2 * idx - 1)
    base = 2 * idx
    nila = nila + sgnv * 4 / (base * (base + 1) * (base + 2))
    sgnv = -sgnv
    px = RND(1) : py = RND(1)
    IF px * px + py * py <= 1 THEN hits = hits + 1
  NEXT idx
  Show "Leibniz", leib
  Show "Nilakantha", nila
  Show "Monte Carlo", 4 * hits / nn
  Show "Machin", 16 * ATN(1 / 5) - 4 * ATN(1 / 239)
END SUB

SUB Show(nm$, num AS FLOAT)
  Say nm$ + SPACE$(14 - LEN(nm$)) + STR$(num, 1, 12) + "   chyba " + STR$(ABS(num - PI))
END SUB

' sito jen pro licha cisla, 1 bit na cislo
SUB Primes
  LOCAL nn, half, idx, mult, prime, cnt, last
  LOCAL comp(17000)
  nn = Ask("Do kolika", 2, 2000000)
  half = (nn - 1) \ 2
  cnt = 1 : last = 2
  IF nn <= 20000 THEN W "2 "
  FOR idx = 1 TO half
    IF (comp(idx \ 60) AND (1 << (idx MOD 60))) = 0 THEN
      prime = 2 * idx + 1
      cnt = cnt + 1
      last = prime
      IF nn <= 20000 THEN W STR$(prime) + " "
      FOR mult = (prime * prime - 1) \ 2 TO half STEP prime
        comp(mult \ 60) = comp(mult \ 60) OR (1 << (mult MOD 60))
      NEXT mult
    ENDIF
  NEXT idx
  IF nn <= 20000 THEN
    EndLine
  ELSE
    Say "(vypis cisel jen do 20000)"
  ENDIF
  Say "Celkem prvocisel: " + STR$(cnt) + "   nejvetsi: " + STR$(last)
END SUB

SUB Collatz
  LOCAL num, steps, peak
  num = Ask("Pocatecni cislo", 1, 1000000000)
  peak = num
  DO
    W STR$(num) + " "
    IF num = 1 THEN EXIT DO
    IF num MOD 2 = 0 THEN
      num = num \ 2
    ELSE
      num = 3 * num + 1
    ENDIF
    steps = steps + 1
    peak = MAX(peak, num)
  LOOP
  EndLine
  Say "Kroku: " + STR$(steps) + "   Maximum: " + STR$(peak)
END SUB

SUB Hanoi
  LOCAL disks
  disks = Ask("Pocet disku", 1, 16)
  MoveDisk disks, "A", "C", "B"
  EndLine
  Say "Tahu: " + STR$(CINT(2 ^ disks) - 1)
END SUB

SUB MoveDisk(cnt, src$, dst$, tmp$)
  IF cnt = 0 THEN EXIT SUB
  MoveDisk cnt - 1, src$, tmp$, dst$
  W src$ + "->" + dst$ + "  "
  MoveDisk cnt - 1, tmp$, dst$, src$
END SUB

' Euklid-Eulerova veta: 2^(p-1) * (2^p - 1)
SUB Perfect
  LOCAL pw, mers, div1, prime
  FOR pw = 2 TO 31
    mers = CINT(2 ^ pw) - 1
    prime = 1
    div1 = 3
    DO WHILE div1 * div1 <= mers
      IF mers MOD div1 = 0 THEN prime = 0 : EXIT DO
      div1 = div1 + 2
    LOOP
    IF prime THEN Say STR$((mers + 1) \ 2 * mers)
  NEXT pw
END SUB

SUB Newton
  LOCAL FLOAT num, guess, nxt
  LOCAL in$
  LOCAL idx
  LINE INPUT "Kladne cislo: ", in$
  num = VAL(in$)
  IF num <= 0 THEN Say "Neplatny vstup: " + in$ : EXIT SUB
  Say "Odmocnina z " + in$
  guess = MAX(num, 1)
  FOR idx = 1 TO 2000
    nxt = (guess + num / guess) / 2
    Say "Krok " + STR$(idx) + ": " + STR$(nxt)
    IF ABS(nxt - guess) <= 1e-15 * nxt THEN EXIT FOR
    guess = nxt
  NEXT idx
END SUB
