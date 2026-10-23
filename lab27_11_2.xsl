<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="xml" encoding="UTF-8" indent="yes"/>

    <xsl:template match="/">
        <PRACOWNICY>
            <xsl:apply-templates select="//PRACOWNICY/ROW">
                <!-- Sortowanie numeryczne według ID_PRAC -->
                <xsl:sort select="ID_PRAC" data-type="number"/>
            </xsl:apply-templates>
        </PRACOWNICY>
    </xsl:template>

    <xsl:template match="ROW">
        <!-- Przepisanie ID_PRAC, ID_ZESP (z węzła nadrzędnego ZESPOLY/ROW) oraz ID_SZEFA jako atrybuty -->
        <PRACOWNIK ID_PRAC="{ID_PRAC}" ID_ZESP="{../../ID_ZESP}" ID_SZEFA="{ID_SZEFA}">
            <!-- Kopiowanie wszystkich podelementów oprócz tych przekształconych na atrybuty -->
            <xsl:copy-of select="*[not(self::ID_PRAC or self::ID_SZEFA)]"/>
        </PRACOWNIK>
    </xsl:template>

</xsl:stylesheet>