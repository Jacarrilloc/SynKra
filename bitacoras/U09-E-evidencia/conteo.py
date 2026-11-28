# U09-E: cuenta los UnitTestResult de un .trx por la clase del testName. Uso: python3 -I conteo.py <archivo.trx>
import collections, sys, xml.etree.ElementTree as E
n = "{http://microsoft.com/schemas/VisualStudio/TeamTest/2010}"
r = E.parse(sys.argv[1]).getroot()
c = collections.Counter(t.get("testName").rsplit(".", 2)[-2] if t.get("testName").count(".") >= 2 else "?" for t in r.iter(f"{n}UnitTestResult"))
for k in sorted(c):
    print(f"{c[k]:4d} {k}")
print(f"{sum(c.values()):4d} total")
