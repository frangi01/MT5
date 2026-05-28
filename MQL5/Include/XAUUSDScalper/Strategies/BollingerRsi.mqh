//+------------------------------------------------------------------+
//| BollingerRsi.mqh                                                 |
//| Strategia 1: estremo Bollinger Bands + RSI veloce.               |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CBollingerRsiStrategy : public CStrategyBase
{
private:
   int m_bands;
   int m_rsi;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_bands = iBands(symbol, timeframe, 20, 0, 2.8, PRICE_CLOSE);
      m_rsi = iRSI(symbol, timeframe, 5, PRICE_CLOSE);
      return (!enabled || (m_bands != INVALID_HANDLE && m_rsi != INVALID_HANDLE));
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      double upper[], middle[], lower[], rsi[];
      MqlRates rates[];
      ArraySetAsSeries(upper, true);
      ArraySetAsSeries(middle, true);
      ArraySetAsSeries(lower, true);
      ArraySetAsSeries(rsi, true);
      ArraySetAsSeries(rates, true);

      if(CopyBuffer(m_bands, 0, 1, 2, middle) < 2 || CopyBuffer(m_bands, 1, 1, 2, upper) < 2 ||
         CopyBuffer(m_bands, 2, 1, 2, lower) < 2 || CopyBuffer(m_rsi, 0, 1, 2, rsi) < 2 ||
         CopyRates(m_symbol, m_timeframe, 1, 2, rates) < 2)
         return false;

      double close = rates[0].close;
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);

      signal.symbol = m_symbol;
      signal.strategy = "BB_RSI";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 18.0;

      if(close > upper[0] && rsi[0] > 85.0)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = middle[0];
         signal.tp_pips = MathAbs(bid - middle[0]) / m_pip_size;
         return true;
      }

      if(close < lower[0] && rsi[0] < 15.0)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = middle[0];
         signal.tp_pips = MathAbs(middle[0] - ask) / m_pip_size;
         return true;
      }

      return false;
   }
};
