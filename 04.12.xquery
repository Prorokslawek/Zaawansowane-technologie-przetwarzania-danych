(: zadanie 5 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
return $ksiazka/author/last

(: zadanie 6 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
for $autor in $ksiazka/author
for $tytul in $ksiazka/title
return
  <ksiazka>
    {$autor}
    {$tytul}
  </ksiazka>

(: zadanie 7 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
for $autor in $ksiazka/author
for $tytul in $ksiazka/title
return
  <ksiazka>
    <autor>{concat($autor/last, $autor/first)}</autor>
    <tytul>{data($tytul)}</tytul>
  </ksiazka>

(: zadanie 8 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
for $autor in $ksiazka/author
for $tytul in $ksiazka/title
return
  <ksiazka>
    <autor>{$autor/last || " " || $autor/first}</autor>
    <tytul>{string($tytul)}</tytul>
  </ksiazka>

(: zadanie 9 :)
<wynik>
{
  for $ksiazka in doc("db/bib/bib.xml")/bib/book
  for $autor in $ksiazka/author
  for $tytul in $ksiazka/title
  return
    <ksiazka>
      <autor>{$autor/last || " " || $autor/first}</autor>
      <tytul>{string($tytul)}</tytul>
    </ksiazka>
}
</wynik>

(: zadanie 10 :)
<imiona>
{
  for $ksiazka in doc("db/bib/bib.xml")/bib/book
  where $ksiazka/title = "Data on the Web"
  for $autor in $ksiazka/author
  return <imie>{string($autor/first)}</imie>
}
</imiona>

(: zadanie 11 - sposób pierwszy :)
<DataOnTheWeb>
{
  doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]
}
</DataOnTheWeb>

(: zadanie 11 - sposób drugi :)
<DataOnTheWeb>
{
  for $ksiazka in doc("db/bib/bib.xml")/bib/book
  where $ksiazka/title = "Data on the Web"
  return $ksiazka
}
</DataOnTheWeb>

(: zadanie 12 :)
<Data>
{
  for $ksiazka in doc("db/bib/bib.xml")/bib/book
  where contains($ksiazka/title, "Data")
  for $autor in $ksiazka/author
  return <nazwisko>{data($autor/last)}</nazwisko>
}
</Data>

(: zadanie 13 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
where contains($ksiazka/title, "Data")
return
  <Data>
    {$ksiazka/title}
    {
      for $autor in $ksiazka/author
      return <nazwisko>{string($autor/last)}</nazwisko>
    }
  </Data>

(: zadanie 14 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
where count($ksiazka/author) <= 2
return $ksiazka/title

(: zadanie 15 :)
for $ksiazka in doc("db/bib/bib.xml")/bib/book
let $liczbaAutorow := count($ksiazka/author)
return
  <ksiazka>
    {$ksiazka/title}
    <autorow>{$liczbaAutorow}</autorow>
  </ksiazka>

(: zadanie 16 :)
let $lata := doc("db/bib/bib.xml")/bib/book/@year
return
  <przedział>{min($lata) || " " || max($lata)}</przedział>

(: zadanie 17 :)
let $ceny := doc("db/bib/bib.xml")/bib/book/price
let $roznica := max($ceny) - min($ceny)
return
  <różnica>{$roznica}</różnica>

(: zadanie 18 :)
let $ksiazki := doc("db/bib/bib.xml")/bib/book
let $minCena := min($ksiazki/price)
return
  <najtańsze>
  {
    for $ksiazka in $ksiazki
    where $ksiazka/price = $minCena
    return
      <najtańsza>
        {$ksiazka/title}
        {$ksiazka/author}
      </najtańsza>
  }
  </najtańsze>

(: zadanie 19 :)
let $ksiazki := doc("db/bib/bib.xml")/bib/book
for $nazwisko in distinct-values($ksiazki/author/last)
return
  <autor>
    <last>{$nazwisko}</last>
    {
      for $ksiazka in $ksiazki
      where $ksiazka/author/last = $nazwisko
      return $ksiazka/title
    }
  </autor>

(: zadanie 20 :)
<wynik>
{
  collection("db/shakespeare")//PLAY/TITLE
}
</wynik>

(: zadanie 21 :)
for $sztuka in collection("db/shakespeare")//PLAY
where some $linia in $sztuka//LINE satisfies contains($linia, "or not to be")
return $sztuka/TITLE

(: zadanie 22 :)
<wynik>
{
  for $sztuka in collection("db/shakespeare")//PLAY
  let $liczbaPostaci := count($sztuka//PERSONA)
  let $liczbaAktow := count($sztuka/ACT)
  let $liczbaScen := count($sztuka//SCENE)
  return
    <sztuka tytul="{$sztuka/TITLE}">
      <postaci>{$liczbaPostaci}</postaci>
      <aktow>{$liczbaAktow}</aktow>
      <scen>{$liczbaScen}</scen>
    </sztuka>
}
</wynik>