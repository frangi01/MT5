//+------------------------------------------------------------------+
//| XAUUSD Modular Scalper                                           |
//| Expert Advisor modulare per MT5 basato sulle strategie descritte |
//| nel file strategie_scalping_xauusd.md.                           |
//|                                                                  |
//| Ogni strategia puo' essere attivata o disattivata tramite input. |
//| Il simbolo predefinito e' XAUUSD.s, quotato a 2 decimali.         |
//+------------------------------------------------------------------+
#property strict
#property version   "1.00"
#property description "EA modulare per scalping XAUUSD.s con strategie attivabili singolarmente."

#include "../Include/XAUUSDScalper/Common.mqh"
#include "../Include/XAUUSDScalper/AccountMonitor.mqh"
#include "../Include/XAUUSDScalper/Filters.mqh"
#include "../Include/XAUUSDScalper/RiskManager.mqh"
#include "../Include/XAUUSDScalper/TradeEngine.mqh"
#include "../Include/XAUUSDScalper/Strategies/BollingerRsi.mqh"
#include "../Include/XAUUSDScalper/Strategies/KeltnerReversion.mqh"
#include "../Include/XAUUSDScalper/Strategies/VwapRubberBand.mqh"
#include "../Include/XAUUSDScalper/Strategies/EmaPullback.mqh"
#include "../Include/XAUUSDScalper/Strategies/SarMacdMomentum.mqh"
#include "../Include/XAUUSDScalper/Strategies/HeikinAshiScalping.mqh"
#include "../Include/XAUUSDScalper/Strategies/AsianBoxBreakout.mqh"
#include "../Include/XAUUSDScalper/Strategies/MicroSRScalp.mqh"
#include "../Include/XAUUSDScalper/Strategies/NewsTrading.mqh"
#include "../Include/XAUUSDScalper/Strategies/OrderBlockFvg.mqh"
#include "../Include/XAUUSDScalper/Strategies/TickVolumeAnomaly.mqh"
#include "../Include/XAUUSDScalper/Strategies/SmartGridHedge.mqh"
#include "../Include/XAUUSDScalper/Strategies/StatArbitrage.mqh"

input string InpTradeSymbol = "XAUUSD.s";       // Simbolo operativo principale
input long   InpMagicNumber = 29052026;         // Magic number dell'EA
input double InpPipSize = 0.01;                 // XAUUSD.s a 2 decimali: 1 pip = 0.01
input double InpRiskPercent = 0.50;             // Rischio percentuale per trade
input double InpFixedLot = 0.01;                // Lotto fisso se il rischio percentuale e' 0
input int    InpSlippagePoints = 20;            // Slippage massimo in punti
input int    InpMaxSpreadPoints = 35;           // Spread massimo consentito in punti
input int    InpMaxPositionsPerSymbol = 3;      // Limite posizioni sul simbolo principale
input bool   InpUseBreakeven = true;            // Attiva spostamento stop a pareggio
input bool   InpUseTrailing = true;             // Attiva trailing stop dinamico
input double InpBreakevenPips = 8.0;            // Profitto minimo per breakeven
input double InpTrailingStartPips = 12.0;       // Profitto minimo per trailing
input double InpTrailingStepPips = 5.0;         // Distanza trailing

input bool   InpUseSessionFilter = true;        // Attiva filtro orario
input int    InpSessionStartHour = 7;           // Ora inizio operativita' server
input int    InpSessionEndHour = 22;            // Ora fine operativita' server
input bool   InpUseNewsPause = true;            // Sospende ingressi durante finestra news manuale
input int    InpNewsPauseBeforeMin = 15;        // Minuti di pausa prima della news
input int    InpNewsPauseAfterMin = 15;         // Minuti di pausa dopo la news
input string InpManualNewsTimes = "";          // Orari news server separati da ; formato yyyy.mm.dd hh:mi

input bool InpEnableBollingerRsi = true;        // Strategia 1
input bool InpEnableKeltner = true;             // Strategia 2
input bool InpEnableVwap = true;                // Strategia 3
input bool InpEnableEmaPullback = true;         // Strategia 4
input bool InpEnableSarMacd = true;             // Strategia 5
input bool InpEnableHeikinAshi = true;          // Strategia 6
input bool InpEnableAsianBox = true;            // Strategia 7
input bool InpEnableMicroSR = true;             // Strategia 8
input bool InpEnableNewsTrading = false;        // Strategia 9, disattivata di default per rischio news
input bool InpEnableOrderBlockFvg = true;       // Strategia 10
input bool InpEnableTickVolume = true;          // Strategia 11
input bool InpEnableSmartGrid = false;          // Strategia 12, disattivata di default per rischio grid
input bool InpEnableStatArb = false;            // Strategia 13, richiede secondo simbolo

input string InpPairSymbol = "XAGUSD.s";        // Simbolo secondario per arbitraggio statistico

CAccountMonitor g_account;
CScalperFilters g_filters;
CRiskManager    g_risk;
CTradeEngine    g_trade;

CBollingerRsiStrategy       g_bollinger;
CKeltnerReversionStrategy   g_keltner;
CVwapRubberBandStrategy     g_vwap;
CEmaPullbackStrategy        g_ema_pullback;
CSarMacdMomentumStrategy    g_sar_macd;
CHeikinAshiScalpingStrategy g_heikin;
CAsianBoxBreakoutStrategy   g_asian_box;
CMicroSRScalpStrategy       g_micro_sr;
CNewsTradingStrategy        g_news_trading;
COrderBlockFvgStrategy      g_order_block;
CTickVolumeAnomalyStrategy  g_tick_volume;
CSmartGridHedgeStrategy     g_smart_grid;
CStatArbitrageStrategy      g_stat_arb;

// Esegue una strategia singola e invia l'ordine solo se il segnale e' valido.
void RunStrategy(CStrategyBase &strategy)
{
   STradeSignal signal;
   ResetSignal(signal);

   if(!strategy.Evaluate(signal))
      return;

   if(signal.direction == SIGNAL_NONE)
      return;

   g_trade.ExecuteSignal(signal, g_risk, g_account);
}

int OnInit()
{
   if(!SymbolSelect(InpTradeSymbol, true))
   {
      Print("Impossibile selezionare il simbolo operativo: ", InpTradeSymbol);
      return INIT_FAILED;
   }

   g_account.Refresh();
   g_filters.Configure(InpTradeSymbol, InpPipSize, InpMaxSpreadPoints, InpUseSessionFilter,
                       InpSessionStartHour, InpSessionEndHour, InpUseNewsPause,
                       InpNewsPauseBeforeMin, InpNewsPauseAfterMin, InpManualNewsTimes);
   g_risk.Configure(InpTradeSymbol, InpPipSize, InpRiskPercent, InpFixedLot);
   g_trade.Configure(InpTradeSymbol, InpMagicNumber, InpPipSize, InpSlippagePoints,
                     InpMaxPositionsPerSymbol, InpUseBreakeven, InpUseTrailing,
                     InpBreakevenPips, InpTrailingStartPips, InpTrailingStepPips);

   bool ok = true;
   ok &= g_bollinger.Init(InpTradeSymbol, PERIOD_M1, InpEnableBollingerRsi, InpPipSize);
   ok &= g_keltner.Init(InpTradeSymbol, PERIOD_M1, InpEnableKeltner, InpPipSize);
   ok &= g_vwap.Init(InpTradeSymbol, PERIOD_M1, InpEnableVwap, InpPipSize);
   ok &= g_ema_pullback.Init(InpTradeSymbol, PERIOD_M1, InpEnableEmaPullback, InpPipSize);
   ok &= g_sar_macd.Init(InpTradeSymbol, PERIOD_M1, InpEnableSarMacd, InpPipSize);
   ok &= g_heikin.Init(InpTradeSymbol, PERIOD_M1, InpEnableHeikinAshi, InpPipSize);
   ok &= g_asian_box.Init(InpTradeSymbol, PERIOD_M5, InpEnableAsianBox, InpPipSize);
   ok &= g_micro_sr.Init(InpTradeSymbol, PERIOD_M1, InpEnableMicroSR, InpPipSize);
   ok &= g_news_trading.Init(InpTradeSymbol, PERIOD_M1, InpEnableNewsTrading, InpPipSize);
   ok &= g_order_block.Init(InpTradeSymbol, PERIOD_M1, InpEnableOrderBlockFvg, InpPipSize);
   ok &= g_tick_volume.Init(InpTradeSymbol, PERIOD_M1, InpEnableTickVolume, InpPipSize);
   ok &= g_smart_grid.Init(InpTradeSymbol, PERIOD_M1, InpEnableSmartGrid, InpPipSize);
   ok &= g_stat_arb.Init(InpTradeSymbol, PERIOD_M1, InpEnableStatArb, InpPipSize, InpPairSymbol);

   if(!ok)
      return INIT_FAILED;

   Print("XAUUSD Modular Scalper inizializzato. Equity realtime: ", DoubleToString(g_account.Equity(), 2));
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   Comment("");
}

void OnTick()
{
   g_account.Refresh();
   g_trade.ManageOpenPositions();

   Comment(g_account.BuildDashboard(InpTradeSymbol));

   if(!g_filters.CanOpenNewTrade())
      return;

   RunStrategy(g_bollinger);
   RunStrategy(g_keltner);
   RunStrategy(g_vwap);
   RunStrategy(g_ema_pullback);
   RunStrategy(g_sar_macd);
   RunStrategy(g_heikin);
   RunStrategy(g_asian_box);
   RunStrategy(g_micro_sr);
   RunStrategy(g_news_trading);
   RunStrategy(g_order_block);
   RunStrategy(g_tick_volume);
   RunStrategy(g_smart_grid);
   RunStrategy(g_stat_arb);
}
