# Strategie di Scalping Breve Termine per Bot MT5 su XAUUSD (Oro)

Questo documento raccoglie un elenco esaustivo di strategie algoritmiche pensate per lo scalping ad altissima frequenza e breve termine sull'asset XAUUSD, ideali per essere implementate tramite Expert Advisor (EA) in MetaTrader 5 (MQL5).

L'Oro è caratterizzato da elevata liquidità, volatilità estrema e movimenti direzionali improvvisi ("spike"). Le strategie per M1, M5 o Tick Data devono tenere conto di questi fattori, oltre a necessitare di condizioni di esecuzione perfette (Spread zero/Raw, bassa latenza VPS, conti ECN).

---

## Categoria 1: Mean Reversion (Ritorno verso la Media)
Queste strategie assumono che i movimenti esplosivi siano spesso seguiti da ritracciamenti elastici. Il bot cerca l'eccesso per posizionarsi contro l'inerzia temporanea, puntando al rientro verso un valore di equilibrio.

### 1. Bollinger Bands Extrema + RSI
*   **Timeframe:** M1.
*   **Logica:** Cerca la sovraestensione del prezzo.
*   **Trigger Entry:** Il prezzo chiude al di fuori delle Bande di Bollinger impostate con una Deviazione Standard molto ampia (es. 2.5 o 3). Contestualmente, un RSI veloce (periodo 3 o 5) si trova in zona di ipercomprato/ipervenduto estremo (>85 per Sell, <15 per Buy).
*   **Uscita:** Take Profit rapido al tocco della banda opposta, oppure al rientro sulla media mobile centrale (SMA 20) della banda. Stop Loss rigido (es. 15-20 pip).

### 2. Keltner Channel Reversion
*   **Timeframe:** M1 / M5.
*   **Logica:** Simile alle Bollinger, ma i Keltner Channels usano l'ATR (Average True Range) per misurare la volatilità, risultando più fluidi.
*   **Trigger Entry:** Chiusura di una candela fuori dalle bande esterne (moltiplicatore ATR > 2). Ingresso in inversione alla prima candela di colore opposto che chiude *all'interno* del canale.
*   **Uscita:** Uscita sulla media mobile centrale.

### 3. VWAP Rubber Band (Elastico sul VWAP)
*   **Timeframe:** M1.
*   **Logica:** Il VWAP (Volume Weighted Average Price) è il prezzo "giusto" per gli istituzionali intraday. Il prezzo tende a gravitare intorno ad esso.
*   **Trigger Entry:** Si calcola la distanza media percentuale tra il prezzo e il VWAP. Quando il prezzo si discosta da questa media storica (spike improvviso senza notizie fondamentali a supporto), si entra contro il movimento puntando al ritorno sul VWAP.
*   **Uscita:** Chiusura parziale o totale al tocco della linea del VWAP.

---

## Categoria 2: Trend Following su Micro-Cicli
Invece di contrastare l'esplosione, queste strategie si accodano al movimento sfruttando le piccolissime prese di beneficio (ritracciamenti).

### 4. EMA Pullback (Micro-Ritracciamenti)
*   **Timeframe:** M1.
*   **Logica:** Definire il trend maggiore e comprare i cali di pochi secondi/minuti.
*   **Setup:** Filtro di trend usando un'EMA 50 o 100 su M5 (inclinata verso l'alto = trend Long).
*   **Trigger Entry:** Su M1, in trend Long, si aspetta che il prezzo ritracci toccando un'EMA veloce (es. EMA 9 o 21). L'ingresso avviene non al tocco, ma alla chiusura di una candela "di reazione" (es. una micro pin-bar rialzista).
*   **Uscita:** Take profit dinamico sui massimi precedenti. Stop loss molto stretto sotto l'ombra della candela di reazione.

### 5. Parabolic SAR & Macd Momentum
*   **Timeframe:** M1.
*   **Logica:** Entrare in posizioni fortemente direzionali quando il momentum riparte.
*   **Trigger Entry:** Il Parabolic SAR cambia direzione (da sopra a sotto il prezzo per i Buy). Il MACD (impostazioni veloci es. 5, 13, 1) incrocia la signal line nella stessa direzione ed è superiore allo zero.
*   **Uscita:** Trailing stop agganciato ai puntini del Parabolic SAR per catturare tutta la sfuriata.

### 6. Heikin Ashi Scalping
*   **Timeframe:** M1.
*   **Logica:** Filtrare il rumore delle candele tradizionali per catturare i micro-trend fluidi.
*   **Trigger Entry:** Ingresso Long alla comparsa di 2 candele Heikin Ashi verdi consecutive (preferibilmente senza ombra inferiore).
*   **Uscita:** Chiusura immediata alla prima candela rossa o candela Doji (incertezza).

---

## Categoria 3: Breakout e Volatilità
Sfruttano la tendenza dell'Oro a rompere livelli di consolidamento per creare nuove espansioni di range. Ideali nelle fasce orarie di apertura delle borse (Londra e New York).

### 7. Asian Box / London Open Breakout
*   **Timeframe:** M5 / M15.
*   **Logica:** Il mercato consolida durante la notte (bassa liquidità asiatica). All'apertura di Londra i volumi esplodono.
*   **Setup:** Il bot calcola il Massimo e il Minimo assoluto del range orario tra le 00:00 e le 08:00 (orario GMT).
*   **Trigger Entry:** Piazzamento di Buy Stop sopra il massimo e Sell Stop sotto il minimo.
*   **Uscita:** Se scatta un ordine, l'altro viene cancellato (OCO - One Cancels Other). Take profit fisso calcolato come 1x o 1.5x l'ampiezza in pip del box asiatico.

### 8. Micro-Support / Resistance Scalp
*   **Timeframe:** M1.
*   **Logica:** Sfrutta la rottura dei massimi o minimi locali formatisi negli ultimi 15-30 minuti.
*   **Trigger Entry:** Il bot identifica tramite un indicatore Fractals i massimi e minimi locali. Piatta un ordine Pendente Breakout appena sopra l'ultimo frattale superiore.
*   **Uscita:** Operazione "Hit and Run". TP di pochissimi pip (es. 10 pip sull'Oro), SL strettissimo sotto la candela di rottura.

### 9. News Trading (Event-Driven Spike)
*   **Timeframe:** Tick Data / M1.
*   **Logica:** Catturare l'esplosione direzionale *durante* il rilascio di un dato macroeconomico (es. NFP, CPI USA).
*   **Trigger Entry:** Il bot si collega a un calendario economico. Pochi secondi prima dell'evento, piazza ordini pendenti Stop in entrambe le direzioni (molto distanziati per evitare lo slippage bidirezionale pre-news).
*   **Uscita:** Chiusura automatica a tempo (es. chiudi la posizione dopo 30 secondi esatti dal rilascio del dato) o con trailing stop aggressivo basato sui Tick.

---

## Categoria 4: Price Action Istituzionale e Volumi (Avanzate)

### 10. Order Block & FVG (Smart Money Concepts) Automatizzati
*   **Timeframe:** M1 / M5.
*   **Logica:** Identificare dove le "mani forti" hanno piazzato grossi ordini nel recente passato e lasciato squilibri di prezzo (Fair Value Gaps - FVG).
*   **Setup:** Il bot deve scannerizzare i Break of Structure (BOS) e mappare le zone in cui il prezzo ha creato un salto (gap tra le candele).
*   **Trigger Entry:** L'ingresso è passivo (Limit Order) quando il prezzo torna indietro ("mitiga") l'Order Block o l'FVG.
*   **Uscita:** Risk:Reward altissimo (spesso 1:3 o 1:5). Stop loss rigidissimo immediatamente fuori dalla zona dell'Order Block.

### 11. Tick Volume Anomaly (Caccia agli Stop)
*   **Timeframe:** Tick Chart o M1.
*   **Logica:** Identificare movimenti manipolativi progettati per far saltare gli Stop Loss dei retail trader prima di invertire la rotta.
*   **Trigger Entry:** Formazione di una candela anomala (es. un corpo minuscolo ma un'ombra lunghissima, tipica pin bar o "doji a gambe lunghe") accompagnata da un *picco estremo nei volumi in tick* (es. volume > 3x la media mobile dei volumi).
*   **Uscita:** Ingresso in direzione opposta all'ombra della candela "killer". TP al 50% dell'ombra della candela anomala.

---

## Categoria 5: Sistemi Matematici e Arbitraggio (Alto Rischio / Complessità)

### 12. Smart Grid Parziale con Copertura (Hedge)
*   **Timeframe:** Indifferente.
*   **Logica:** L'Oro si muove molto, se la posizione va contro, si aprono posizioni di recupero (Grid/Martingala). *Estremamente rischioso su XAUUSD senza filtri.*
*   **Il trucco dell'esperto:** Anziché raddoppiare la posizione (martingala pura) fino a bruciare il conto, il bot apre griglie a distanza fissa MA inserisce posizioni di *Hedge* (copertura opposta) quando l'esposizione totale raggiunge un livello critico di drawdown, congelando la perdita temporanea in attesa di un rintracciamento maggiore.

### 13. Statistical Arbitrage (Pairs Trading Intra-market)
*   **Timeframe:** Tick.
*   **Logica:** Sfrutta la correlazione storica tra asset correlati. Ad esempio XAUUSD (Oro in Dollari) contro XAGUSD (Argento) o contro USDJPY (correlazione spesso inversa).
*   **Trigger Entry:** Il bot monitora costantemente lo "spread" statistico tra il grafico dell'Oro e quello dell'Argento. Quando la divergenza tra i due diverge oltre "Z-Score" di 2 o 3, si compra l'asset sottoperformante e si vende allo scoperto l'asset sovraperformante.
*   **Uscita:** Chiusura di entrambe le posizioni simultaneamente quando lo spread torna a zero (media storica).

---

## Requisiti Tecnici Essenziali per i Bot MQL5 sull'Oro

Indipendentemente dalla strategia scelta, un bot professionale per XAUUSD *deve* incorporare questi filtri a livello di codice MQL5:

1.  **Filtro Spread:** Lo spread sull'oro fluttua. Il bot deve impedire le aperture (soprattutto in Mean Reversion) se lo spread supera una soglia massima (es. `if(MarketInfo(Symbol(), MODE_SPREAD) > MaxSpread) return;`).
2.  **Slippage Control:** Durante la volatilità estrema, il prezzo eseguito sarà diverso da quello richiesto. Limitare lo slippage accettabile negli ordini di invio (parametro `slippage` in `OrderSend` o `OrderSendAsync`).
3.  **Filtro Orario (Session Trading):** Disabilitare lo scalping asiatico durante le ore di punta USA, e viceversa.
4.  **Filtro News:** Integrazione via WebRequest con API di calendari economici (es. ForexFactory) per "congelare" l'EA da 15 minuti prima a 15 minuti dopo le news ad alto impatto (rosse).
5.  **Trailing Stop Dinamico / Breakeven:** L'Oro inverte rapidamente. È vitale spostare subito lo Stop Loss a pari ("Breakeven") non appena si raggiunge un profitto minimo e poi far partire un Trailing Stop passo-passo.
