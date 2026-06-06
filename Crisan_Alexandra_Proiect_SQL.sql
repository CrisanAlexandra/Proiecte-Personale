/* TASK 1
Extrage o listă de comenzi care să permită înțelegerea structurii unei tranzacții
 Include informații despre valoarea totală, taxele și costurile asociate fiecărei comenzi.
*/

 SELECT SalesOrderID,OrderDate,DueDate, ShipDate, CustomerID, SalesPersonID, SubTotal,TaxAmt,Freight,TotalDue
 FROM Sales.SalesOrderHeader;

 --Am ales informatii despre ID (pentru ca sunt PK si sunt unice), despre datele de livrare,
 --ID-ul care este unic despre clienti si vanzatori si info despre sume (freight = cheltuieli de transport)

/*TASK 2
Determină câte comenzi au fost plasate în total în baza de date.
 Rezultatul trebuie să fie un singur indicator numeric.
*/

 SELECT COUNT(SalesOrderID) AS TotalComenzi
 FROM Sales.SalesOrderHeader;

 --Am folosit COUNT pentru cheia unica (ID) si am pus un alias 

 /*TASK 3
 Calculează valoarea totală generată din toate comenzile.
 Acest indicator este unul dintre cei mai importanți pentru management.
*/

 SELECT SUM(TotalDue) as ValoareTotala
 FROM Sales.SalesOrderHeader;

--Total due este valoarea totala a comenzii si cu un SUM am adunat toate comenzile

/*TASK 4
Determină cât cheltuie, în medie, un client într-o comandă.
 Acest KPI este folosit pentru a evalua comportamentul de cumpărare.
*/

SELECT CustomerID, AVG(TotalDue) AS ValoareMediePerClient
FROM Sales.SalesOrderHeader
GROUP BY CustomerID;

--Am facut o valoare medie per client definita ca media valorii totale a comenzilor grupate pe clienti

/*TASK 5 
Calculează câți clienți diferiți au plasat comenzi.
 Nu trebuie să numeri duplicatele.
*/

SELECT COUNT(DISTINCT(CustomerID)) AS ClientiDiferiti
FROM Sales.SalesOrderHeader;
--am facut un distinct ca sa am clientii unici si i-am numarat cu count


/* TASK 6 
Construiește un dataset care să arate, pentru fiecare comandă, ce produse au fost incluse și în ce cantitate.*/

SELECT 
HEADER.SalesOrderID,
HEADER.SalesOrderNumber,
HEADER.PurchaseOrderNumber,
HEADER.TotalDue,
HEADER.ShipDate,
DETAIL.OrderQty,
DETAIL.ProductID
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID;
--Am facut un join cu tabelul de detail pentru a aduce cantitatea si codul produsului prin cheia primara SalesOrderID
--din header am pastrat cateva detalii despre comenzi

/* TASK 7
Extinde datasetul anterior astfel încât să incluzi informații descriptive despre produse (ex: nume, prețuri).
*/

SELECT 
HEADER.SalesOrderID,
HEADER.SalesOrderNumber,
HEADER.PurchaseOrderNumber,
HEADER.TotalDue,
HEADER.ShipDate,
DETAIL.OrderQty,
DETAIL.ProductID,
PRODUS.Name,
PRODUS.Color,
PRODUS.ListPrice,
PRODUS.Weight,
PRODUS.WeightUnitMeasureCode,
PRODUS.Size,
PRODUS.SizeUnitMeasureCode
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID;

--Am adus detalii din production.product despre culoare, marime, pret, greutate 

/*TASK 8
Adaugă în rezultat categoria mai detaliată a produselor (subcategorie).
 Scopul este să poți analiza vânzările la nivel de grupuri de produse.
*/
SELECT 
HEADER.SalesOrderID,
HEADER.SalesOrderNumber,
HEADER.PurchaseOrderNumber,
HEADER.TotalDue,
HEADER.ShipDate,
DETAIL.OrderQty,
DETAIL.ProductID,
PRODUS.Name,
PRODUS.Color,
PRODUS.ListPrice,
PRODUS.Weight,
PRODUS.WeightUnitMeasureCode,
PRODUS.Size,
PRODUS.SizeUnitMeasureCode,
SUBCATEGORIE.ProductSubcategoryID,
SUBCATEGORIE.Name AS NumeSubcategorie
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID
INNER JOIN Production.ProductSubcategory as SUBCATEGORIE
ON PRODUS.ProductSubcategoryID=SUBCATEGORIE.ProductSubcategoryID;

--Am facut inca un join cu subcategoria de unde am adus numele subcategoriei si id-ul subcategoriei

/*TASK 9
Completează datasetul cu informații despre furnizorii produselor.
 Ține cont că nu toate produsele pot avea furnizor asociat.
*/
SELECT 
HEADER.SalesOrderID,
HEADER.SalesOrderNumber,
HEADER.PurchaseOrderNumber,
HEADER.TotalDue,
HEADER.ShipDate,
DETAIL.OrderQty,
DETAIL.ProductID,
PRODUS.Name AS NumeProdus,
PRODUS.Color,
PRODUS.ListPrice,
PRODUS.Weight,
PRODUS.WeightUnitMeasureCode,
PRODUS.Size,
PRODUS.SizeUnitMeasureCode,
SUBCATEGORIE.ProductSubcategoryID,
SUBCATEGORIE.Name AS NumeSubcategorie,
PRODVEND.BusinessEntityID,
VENDOR.AccountNumber,
VENDOR.Name AS VendorName
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID
INNER JOIN Production.ProductSubcategory as SUBCATEGORIE
ON PRODUS.ProductSubcategoryID=SUBCATEGORIE.ProductSubcategoryID
LEFT JOIN Purchasing.ProductVendor AS PRODVEND
ON PRODUS.ProductID = PRODVEND.ProductID
LEFT JOIN Purchasing.Vendor AS VENDOR
ON PRODVEND.BusinessEntityID=VENDOR.BusinessEntityID;

--am ales sa fac left join pentru ca vreau sa pastrez toate liniile din setul de date creat si sa aduc vendorul
--doar acolo unde exista valoare in ambele tabele
--left join pt ca tabela principala (stg) are mai multe randuri pe care sa le pastrez 
--vreau sa pastrez toata tabela principala, daca nu exista corespondent aduce null

/*TASK 10
Pentru fiecare comandă, determină:
-câte produse diferite conține
-cantitatea totală comandată
-valoarea totală
Sortează setul de date astfel incat comenzile cu cele mai multe produse diferite să apară primele.
*/

SELECT
HEADER.SalesOrderID,
COUNT(DISTINCT DETAIL.ProductID) AS ProduseDiferite,
SUM(DETAIL.OrderQty) AS CantitateTotalaComanda,
HEADER.TotalDue AS ValoareTotala
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID
INNER JOIN Production.ProductSubcategory as SUBCATEGORIE
ON PRODUS.ProductSubcategoryID=SUBCATEGORIE.ProductSubcategoryID
LEFT JOIN Purchasing.ProductVendor AS PRODVEND
ON PRODUS.ProductID = PRODVEND.ProductID
LEFT JOIN Purchasing.Vendor AS VENDOR
ON PRODVEND.BusinessEntityID=VENDOR.BusinessEntityID
GROUP BY HEADER.SalesOrderID, HEADER.TotalDue
ORDER BY ProduseDiferite DESC;

--am pastrat tabela generata la ex anterioare dar am afisat doar coloanele relevante
--am facut un group by de sales order id sa imi arate o sg data comenzile
--am facut un count distinct de produse sa afisez cate prod unice sunt in fiecare comanda
--am facut o suma de cantitate 
--valoarea totala o aveam in total due 

/*TASK 11
Calculează pentru fiecare client:
●	valoarea totală generată
●	numărul de comenzi
*/

SELECT TOP(50)
SUM(TotalDue) as ValoareTotala,
CustomerID AS Clienti,
COUNT(SalesOrderID) AS NrComenzi
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY ValoareTotala DESC;

--Am facut suma de total due ca val totala
--am facut count de comenzi
--am grupat dupa clienti 
--am facut un top 50 si am ordonat desc ca sa ii vad pe cei mai importanti prima data

/*TASK 12
Analizează cât de des cumpără clienții și cât cheltuie.
 Include indicatori care reflectă atât frecvența, cât și valoarea comenzilor. 
*/

SELECT 
HEADER.CustomerID,
COUNT(DISTINCT HEADER.SalesOrderID) AS FrecventaComanda,
SUM(DETAIL.LineTotal) AS ValoareaTotala,
AVG(DETAIL.LineTotal) AS ValoareMedieComanda
FROM Sales.SalesOrderHeader AS HEADER
JOIN Sales.SalesOrderDetail AS DETAIL
ON HEADER.SalesOrderID= DETAIL.SalesOrderID
GROUP BY HEADER.CustomerID
ORDER BY ValoareMedieComanda DESC ;

--am definit frecventa ca si nr de comenzi plasate
--am numarat cate comenzi diferite s-au plasat per client
--am facut o medie a cheltuielilor per client din linetotal
--am grupat pe clienti

/*TASK 13
Determină cât de bine performează fiecare subcategorie de produse.
 Include atât volumul vânzărilor cât și numărul de comenzi.
*/

SELECT
SUBCATEGORIE.ProductSubcategoryID AS SubcategorieProduse,
SUM(DETAIL.LineTotal) AS VolumulVanzarilor,
COUNT (DISTINCT HEADER.SalesOrderID) AS NumarComenzi,
SUBCATEGORIE.Name AS NumeSubcategorie 
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail as DETAIL
ON HEADER.SalesOrderID=DETAIL.SalesOrderID

INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID

INNER JOIN Production.ProductSubcategory as SUBCATEGORIE
ON PRODUS.ProductSubcategoryID=SUBCATEGORIE.ProductSubcategoryID
GROUP BY SUBCATEGORIE.ProductSubcategoryID, SUBCATEGORIE.Name;


-- din Header am luam volumul vanzarilor (sum de LineTotal) si numarul de comenzi (count de salesorderID)
-- am facut join cu Detail pentru ProductID
-- am facut join cu Production.Product (prin ProductID) pentru ProductSubcategoryID
-- am facut join cu ProductSubcategory (prin ProductSubcategoryID) din care mi-am adus codul de subcategorie si numele
-- pe codul subcategoriei si numele am facut groupby sa imi afiseze fiecare subcategorie o data

/*TASK 14
Determină produsele cele mai performante din punct de vedere al vânzărilor.
 Ia în calcul atât valoarea totală cât și cantitatea vândută.
*/
SELECT 
DETAIL.ProductID,
SUM(DETAIL.OrderQty) AS CantitateVanduta,
SUM(DETAIL.LineTotal) AS ValoareaTotala
FROM Sales.SalesOrderDetail AS DETAIL
GROUP BY DETAIL.ProductID
ORDER BY SUM(DETAIL.LineTotal) DESC;

--am ales ca fiind relevante coloanele OrderQTY, LineTotal si ProductID din tabela Sales.SalesOrderDetail
--pt cantitatea vanduta am facut o suma de cantitate (ORDERQTY)
--pt val totala am facut suma de linetotal (linetotal=cantitea*pretul prod)
--am grupat pe ID si am ordonat desc


/*TASK 15
Analizează cât contribuie fiecare furnizor la vânzările totale.
 Include și informații despre diversitatea produselor furnizate (count produse).
*/
SELECT 
VENDOR.Name AS NumeFurnizor,
SUM(DETAIL.LineTotal) AS VanzariTotale,
COUNT(DISTINCT PRODUS.ProductID) AS NumarProduse
FROM Sales.SalesOrderDetail as DETAIL
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID=PRODUS.ProductID
INNER JOIN Purchasing.ProductVendor AS PRODVEND
ON PRODUS.ProductID = PRODVEND.ProductID
INNER JOIN Purchasing.Vendor AS VENDOR
ON PRODVEND.BusinessEntityID=VENDOR.BusinessEntityID
GROUP BY VENDOR.Name
ORDER BY SUM(DETAIL.LineTotal) DESC;

--am facut inner join intre salesorderdetail pt vanzuri,production.product pt codul produsului si product vendor pt codul de furnizor
--si cu vendor pt denumirea furnizorului
--am facut inner join ca sa nu am nuluri (erau 190 produse nealocate unui furnizor)
--am grupat dupa vendor si am calculat total vanzari si cate produse sunt alocate fiecaruia

/*TASK16
Identifică clienții care plasează multe comenzi (peste 5), dar generează o valoare totală relativ mică ( sub medie).
*/

SELECT CustomerID,
COUNT(SalesOrderID) AS NrComenzi,
SUM(TotalDue) AS TotalValoare
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
HAVING COUNT(SalesOrderID) > 5
AND SUM(TotalDue) < (SELECT AVG(TotalDue) FROM Sales.SalesOrderHeader);

--am facut un count de comenzi din sales order id (nr comenzi plasate)
--am facut suma de total due care e totalul vanzarilor
--am grupat dupa clienti
--am pus conditia ca nr comenzilor sa fie peste 5 si totalul vanzarilor sa fie mai mic decat media vanzarilor 

/*TASK 17
Clasifică produsele în funcție de:
●	valoarea medie
●	volumul vândut
👉 Scop:
 diferențiere între produse “premium” și “de volum”
●	produsele premium (High Value) sunt cele care au prețul mediu per unitate > 1000
●	produsele de volum (Low Value) sunt cele care au prețul mediu ≤ 1000
*/

SELECT PRODUSE.Name AS NumeProduse,
SUM(DETAIL.OrderQty) AS CantitateTotala,
AVG(DETAIL.LineTotal / NULLIF(DETAIL.OrderQty,0)) AS PretMediu,
CASE WHEN AVG(DETAIL.LineTotal / NULLIF(DETAIL.OrderQty,0)) > 1000 THEN 'Premium'
     ELSE 'Valoare Mica'
     END AS TipProdus
FROM Sales.SalesOrderDetail AS DETAIL
JOIN Production.Product AS PRODUSE
    ON DETAIL.ProductID = PRODUSE.ProductID
GROUP BY PRODUSE.Name;

--am facut join de production.product cu sales order detail sa imi aduc numele produselor, cantitatea, line total
--am pus conditie ca produsele cu pret mediu mai mare de 1000 sa fie premium iar celelalte sa fie cu valoare mica
---am grupat pe numele produsului

/*TASK 18
Identifică subcategoriile care performează sub media generală a vânzărilor.
*/

WITH VanzariSubcategorie AS 
    (SELECT
     SubcategorieProdus.Name AS Subcategorie,
        SUM(DETAIL.LineTotal) AS VanzariTotale
    FROM Sales.SalesOrderDetail AS DETAIL
    JOIN Production.Product AS PRODUSE
        ON DETAIL.ProductID = PRODUSE.ProductID
    JOIN Production.ProductSubcategory AS SubcategorieProdus
        ON PRODUSE.ProductSubcategoryID = SubcategorieProdus.ProductSubcategoryID
    GROUP BY SubcategorieProdus.Name
)

SELECT *
FROM VanzariSubcategorie
WHERE VanzariTotale < (
    SELECT AVG(VanzariTotale)
    FROM VanzariSubcategorie
);
--Am facut un CTE pentru a calcula vanzarile totale pt fiecare subcategorie
--am adus cele 3 tabele detail, subcategory si product pentru a calcula vanzarile pe subcategorii
--am facut un nou select in care am facut referinta la cte 
--am pus conditie cu where sa imi aduca vanzarile totale din cte care sunt mai mici decat media vanzarilor

/*TASK 19
Împarte clienții în categorii (ex: High / Medium / Low) în funcție de valoarea generată.
*/
--line total folosesc cand se refera la val produselor
--total due folosesc cand se refera la tot venitul generat de un client (val prod + taxele platite + cost transp)

SELECT
CustomerID,
SUM(TotalDue) AS TotalVanzari,
CASE
WHEN SUM(TotalDue) > 10000 THEN 'High'
WHEN SUM(TotalDue) BETWEEN 5000 AND 10000 THEN 'Medium'
ELSE 'Low'
END AS CategorieClient
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY TotalVanzari DESC;
--am adus din tabela de header customer id, totalul de vanzari 
--am pus conditia de case when pentru total vanzari mai mare de 10000 sa afiseze high, intre 5k si 10 k medium si in rest low
--am denumit coloana categorie client si am grupat dupa clienti ca sa apara doar o singura data fiecare id client

/*TASK 20
Construiește un dataset final care să poată fi folosit pentru analiză ulterioară în Excel.
Acesta trebuie să conțină:
●	informații despre comandă (dată, client)
●	informații despre produs (nume, subcategorie)
●	informații despre furnizor
●	cantitate și valoare
●	cel puțin o coloană calculată relevantă pentru analiză (ex: profit estimat, year, month)

*/

SELECT
HEADER.SalesOrderID,
HEADER.OrderDate,
HEADER.CustomerID,
PRODUS.ProductID,
PRODUS.Name AS NumeProdus,
SUBCATEGORIE.ProductSubcategoryID,
SUBCATEGORIE.Name AS NumeSubcategorie,
CATEGORIE.ProductCategoryID,
CATEGORIE.Name AS NumeCategorie,
VENDOR.BusinessEntityID AS VendorID,
VENDOR.Name AS NumeVendor,
DETAIL.OrderQty,
DETAIL.UnitPrice,
DETAIL.LineTotal,
YEAR(HEADER.OrderDate) AS AnulComenzii,
MONTH(HEADER.OrderDate) AS LunaComenzii,
DETAIL.LineTotal * 0.2 AS ProfitEstimat
FROM Sales.SalesOrderHeader AS HEADER
INNER JOIN Sales.SalesOrderDetail AS DETAIL
ON HEADER.SalesOrderID = DETAIL.SalesOrderID
INNER JOIN Production.Product AS PRODUS
ON DETAIL.ProductID = PRODUS.ProductID
LEFT JOIN Production.ProductSubcategory AS SUBCATEGORIE
ON PRODUS.ProductSubcategoryID = SUBCATEGORIE.ProductSubcategoryID
LEFT JOIN Production.ProductCategory AS CATEGORIE
ON SUBCATEGORIE.ProductCategoryID = CATEGORIE.ProductCategoryID
LEFT JOIN Purchasing.ProductVendor AS PRODUCTVENDOR
ON PRODUS.ProductID = PRODUCTVENDOR.ProductID
LEFT JOIN Purchasing.Vendor AS VENDOR
ON PRODUCTVENDOR.BusinessEntityID = VENDOR.BusinessEntityID;
--am adus id de comanda, data de comanda, id client din header
--ID produs si nume produs din product
--id subcategorie si nume subcategorie din productsubcategory
--id categorie si nume categorie din product category
--id vendor si nume vendor din vendor
--cantitate comandata, pret vanzare si line total din detail
--am extras anul si luna din order date din header
--am calculat profit estimat din line total din detil