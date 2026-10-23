<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <xsl:template match="/">
        <html>
            <head>
                <meta charset="UTF-8"/>
                <title>Zespoły i pracownicy</title>
            </head>
            <body>
                <h1>ZESPOŁY:</h1>

                <!-- Zadanie 6b, 9: Numerowana lista linków (podejście regułowe z mode="spis") -->
                <ol>
                    <xsl:apply-templates select="ZESPOLY/ROW" mode="spis"/>
                </ol>

                <!-- Zadanie 7: Szczegóły zespołów (podejście regułowe z mode="szczegoly") -->
                <xsl:apply-templates select="ZESPOLY/ROW" mode="szczegoly"/>
            </body>
        </html>
    </xsl:template>

    <!-- Szablon dla spisu zespołów (linki do kotwic #ID_ZESP) -->
    <xsl:template match="ROW" mode="spis">
        <li>
            <a href="#{ID_ZESP}">
                <xsl:value-of select="NAZWA"/>
            </a>
        </li>
    </xsl:template>

    <!-- Szablon dla szczegółów każdego zespołu -->
    <xsl:template match="ROW" mode="szczegoly">
        <h2 id="{ID_ZESP}">
            NAZWA: <xsl:value-of select="NAZWA"/><br/>
            ADRES: <xsl:value-of select="ADRES"/>
        </h2>

        <!-- Zadanie 14: Tabela generowana tylko gdy liczba pracowników > 0 -->
        <xsl:if test="count(PRACOWNICY/ROW) > 0">
            <table border="1">
                <tr>
                    <th>Nazwisko</th>
                    <th>Etat</th>
                    <th>Zatrudniony</th>
                    <th>Placa pod.</th>
                    <th>Szef</th>
                </tr>
                <!-- Zadanie 10: Sortowanie pracowników alfabetycznie wg nazwiska -->
                <xsl:apply-templates select="PRACOWNICY/ROW">
                    <xsl:sort select="NAZWISKO"/>
                </xsl:apply-templates>
            </table>
        </xsl:if>

        <!-- Zadanie 13: Informacja o liczbie pracowników pod tabelą -->
        <p>Liczba pracowników: <xsl:value-of select="count(PRACOWNICY/ROW)"/></p>
    </xsl:template>

    <!-- Szablon dla pojedynczego pracownika w tabeli -->
    <xsl:template match="PRACOWNICY/ROW">
        <tr>
            <td><xsl:value-of select="NAZWISKO"/></td>
            <td><xsl:value-of select="ETAT"/></td>
            <td><xsl:value-of select="ZATRUDNIONY"/></td>
            <td><xsl:value-of select="PLACA_POD"/></td>
            <td>
                <!-- Zadanie 11, 12: Wyszukiwanie nazwiska szefa za pomocą funkcji current() -->
                <xsl:choose>
                    <xsl:when test="ID_SZEFA and ID_SZEFA != ''">
                        <xsl:value-of select="//PRACOWNICY/ROW[ID_PRAC = current()/ID_SZEFA]/NAZWISKO"/>
                    </xsl:when>
                    <xsl:otherwise>brak</xsl:otherwise>
                </xsl:choose>
            </td>
        </tr>
    </xsl:template>

</xsl:stylesheet>