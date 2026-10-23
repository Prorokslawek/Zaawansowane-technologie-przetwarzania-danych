(: ============================================================ :)
(: ZADANIA DO DOKUMENTU Z BIBLIOGRAFIĄ (db/bib/bib.xml)        :)
(: ============================================================ :)

(: Zadanie 5 :)
doc("db/bib/bib.xml")//author/last

(: Zadanie 6 :)
for $b in doc("db/bib/bib.xml")//book,
    $t in $b/title,
    $a in $b/author
return 
  <ksiazka>
    {$a}
    {$t}
  </ksiazka>

(: Zadanie 7 :)
for $b in doc("db/bib/bib.xml")//book,
    $t in $b/title,
    $a in $b/author
return 
  <ksiazka>
    <autor>{$a/last/text() || $a/first/text()}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>

(: Zadanie 8 :)
for $b in doc("db/bib/bib.xml")//book,
    $t in $b/title,
    $a in $b/author
return 
  <ksiazka>
    <autor>{$a/last/text() || " " || $a/first/text()}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>

(: Zadanie 9 :)
<wynik>
{
  for $b in doc("db/bib/bib.xml")//book,
      $t in $b/title,
      $a in $b/author
  return 
    <ksiazka>
      <autor>{$a/last/text() || " " || $a/first/text()}</autor>
      <tytul>{$t/text()}</tytul>
    </ksiazka>
}
</wynik>

(: Zadanie 10 :)
<imiona>
{
  for $a in doc("db/bib/bib.xml")//book[title = "Data on the Web"]/author
  return <imie>{$a/first/text()}</imie>
}
</imiona>

(: Zadanie 11 - Sposób 1: za pomocą wyrażenia ścieżkowego :)
<DataOnTheWeb>
  { doc("db/bib/bib.xml")//book[title = "Data on the Web"] }
</DataOnTheWeb>

(: Zadanie 11 - Sposób 2: za pomocą klauzuli WHERE :)
<DataOnTheWeb>
{
  for $b in doc("db/bib/bib.xml")//book
  where $b/title = "Data on the Web"
  return $b
}
</DataOnTheWeb>

(: Zadanie 12 :)
<Data>
{
  for $a in doc("db/bib/bib.xml")//book[contains(title, "Data")]/author
  return <nazwisko>{$a/last/text()}</nazwisko>
}
</Data>

(: Zadanie 13 :)
<Data>
{
  for $b in doc("db/bib/bib.xml")//book[contains(title, "Data")]
  return (
    $b/title,
    for $a in $b/author
    return <nazwisko>{$a/last/text()}</nazwisko>
  )
}
</Data>

(: Zadanie 14 :)
doc("db/bib/bib.xml")//book[count(author) <= 2]/title

(: Zadanie 15 :)
for $b in doc("db/bib/bib.xml")//book
return 
  <ksiazka>
    {$b/title}
    <autorow>{count($b/author)}</autorow>
  </ksiazka>

(: Zadanie 16 :)
<przedział>{min(doc("db/bib/bib.xml")//book/@year) || " " || max(doc("db/bib/bib.xml")//book/@year)}</przedział>

(: Zadanie 17 :)
<różnica>{max(doc("db/bib/bib.xml")//book/price) - min(doc("db/bib/bib.xml")//book/price)}</różnica>

(: Zadanie 18 :)
<najtańsze>
{
  let $min_price := min(doc("db/bib/bib.xml")//book/price)
  for $b in doc("db/bib/bib.xml")//book[price = $min_price]
  return 
    <najtańsza>
      {$b/title}
      {$b/author}
    </najtańsza>
}
</najtańsze>

(: Zadanie 19 :)
for $last in distinct-values(doc("db/bib/bib.xml")//author/last)
return 
  <autor>
    <last>{$last}</last>
    {
      for $b in doc("db/bib/bib.xml")//book[author/last = $last]
      return $b/title
    }
  </autor>


(: ============================================================ :)
(: ZADANIA DO SZTUK SZEKSPIRA (collection("db/shakespeare"))   :)
(: ============================================================ :)

(: Zadanie 20 :)
<wynik>
{
  collection("db/shakespeare")/PLAY/TITLE
}
</wynik>

(: Zadanie 21 :)
collection("db/shakespeare")/PLAY[.//LINE[contains(., "or not to be")]]/TITLE

(: Zadanie 22 :)
<wynik>
{
  for $p in collection("db/shakespeare")/PLAY
  return 
    <sztuka tytul="{$p/TITLE}">
      <postaci>{count($p//PERSONA)}</postaci>
      <aktow>{count($p/ACT)}</aktow>
      <scen>{count($p//SCENE)}</scen>
    </sztuka>
}
</wynik>