# Struttura progetto EA MT5 XAUUSD Modular Scalper

Questo progetto implementa un Expert Advisor MT5 modulare per `XAUUSD.s`, pensato per un simbolo oro quotato a 2 decimali. L'input `InpPipSize` e' impostato a `0.01`, quindi 1 pip corrisponde a 0.01 di prezzo.

## File principali

- `MQL5/Experts/XAUUSD_Modular_Scalper.mq5`: file principale dell'EA. Espone tutti gli input, inizializza filtri, rischio, account realtime, motore ordini e strategie.
- `MQL5/Include/XAUUSDScalper/Common.mqh`: tipi comuni, segnali, conversione pip/prezzo, conteggio posizioni e classe base delle strategie.
- `MQL5/Include/XAUUSDScalper/AccountMonitor.mqh`: legge realtime `Balance`, `Equity`, margine libero, profitto aperto e drawdown. Questi valori sono mostrati con `Comment()` sul grafico.
- `MQL5/Include/XAUUSDScalper/Filters.mqh`: contiene filtro spread, filtro orario e pausa news manuale.
- `MQL5/Include/XAUUSDScalper/RiskManager.mqh`: calcola il lotto usando equity realtime e distanza stop loss, oppure usa lotto fisso se `InpRiskPercent` e' 0.
- `MQL5/Include/XAUUSDScalper/TradeEngine.mqh`: invia ordini market, stop e limit, gestisce breakeven e trailing stop.

## Strategie incluse

Ogni strategia ha un file dedicato in `MQL5/Include/XAUUSDScalper/Strategies/` e una flag nel file principale:

- `BollingerRsi.mqh`: Bollinger Bands estrema + RSI veloce.
- `KeltnerReversion.mqh`: rientro nel canale Keltner dopo eccesso ATR.
- `VwapRubberBand.mqh`: ritorno elastico verso VWAP calcolato da prezzi tipici e tick volume.
- `EmaPullback.mqh`: pullback su EMA M1 filtrato da trend EMA M5.
- `SarMacdMomentum.mqh`: cambio direzione Parabolic SAR con conferma MACD.
- `HeikinAshiScalping.mqh`: due candele Heikin Ashi consecutive nella stessa direzione.
- `AsianBoxBreakout.mqh`: ordine stop sopra il massimo del box asiatico.
- `MicroSRScalp.mqh`: breakout su frattale locale.
- `NewsTrading.mqh`: modulo spike news con ordini stop, disattivato di default.
- `OrderBlockFvg.mqh`: approssimazione automatica di BOS + Fair Value Gap.
- `TickVolumeAnomaly.mqh`: pin bar con volume tick anomalo.
- `SmartGridHedge.mqh`: hedge prudente su grid in drawdown, disattivato di default.
- `StatArbitrage.mqh`: z-score tra XAUUSD.s e simbolo correlato, disattivato di default.

## Installazione in MetaTrader 5

1. Copiare `MQL5/Experts/XAUUSD_Modular_Scalper.mq5` nella cartella `MQL5/Experts` del terminale MT5.
2. Copiare tutta la cartella `MQL5/Include/XAUUSDScalper` nella cartella `MQL5/Include` del terminale, oppure compilare direttamente dalla repo mantenendo la struttura relativa `MQL5/Experts` e `MQL5/Include`.
3. Aprire MetaEditor, compilare `XAUUSD_Modular_Scalper.mq5` e caricare l'EA su un grafico `XAUUSD.s`.

## Note operative

- `InpEnable...` accende o spegne ogni strategia.
- `InpMaxSpreadPoints` blocca nuove entrate se lo spread supera la soglia.
- `InpManualNewsTimes` accetta orari server separati da `;`, per esempio `2026.05.29 14:30;2026.06.05 14:30`.
- Strategie news, grid e arbitraggio sono disattivate di default perche' richiedono condizioni broker, latenza e rischio molto controllati.
- Prima dell'uso reale va eseguito backtest su tick reali e forward test su demo/cent.
