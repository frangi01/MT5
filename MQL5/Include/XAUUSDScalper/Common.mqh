//+------------------------------------------------------------------+
//| Common.mqh                                                       |
//| Tipi, costanti e funzioni comuni usate da tutti i moduli EA.     |
//+------------------------------------------------------------------+
#property strict

enum ESignalDirection
{
   SIGNAL_NONE = 0,
   SIGNAL_BUY = 1,
   SIGNAL_SELL = -1
};

enum ESignalOrderMode
{
   ORDER_MODE_MARKET = 0,
   ORDER_MODE_PENDING_STOP = 1,
   ORDER_MODE_PENDING_LIMIT = 2
};

struct STradeSignal
{
   ESignalDirection direction;
   ESignalOrderMode order_mode;
   string symbol;
   string strategy;
   double entry;
   double stop_loss;
   double take_profit;
   double sl_pips;
   double tp_pips;
   bool close_opposite;
   int expiration_minutes;
};

void ResetSignal(STradeSignal &signal)
{
   signal.direction = SIGNAL_NONE;
   signal.order_mode = ORDER_MODE_MARKET;
   signal.symbol = "";
   signal.strategy = "";
   signal.entry = 0.0;
   signal.stop_loss = 0.0;
   signal.take_profit = 0.0;
   signal.sl_pips = 0.0;
   signal.tp_pips = 0.0;
   signal.close_opposite = false;
   signal.expiration_minutes = 0;
}

double NormalizeSymbolPrice(const string symbol, const double price)
{
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   return NormalizeDouble(price, digits);
}

double PipToPrice(const double pips, const double pip_size)
{
   return pips * pip_size;
}

bool IsNewBar(const string symbol, const ENUM_TIMEFRAMES timeframe, datetime &last_bar_time)
{
   datetime current = iTime(symbol, timeframe, 0);
   if(current <= 0 || current == last_bar_time)
      return false;
   last_bar_time = current;
   return true;
}

int CountPositionsByMagic(const string symbol, const long magic)
{
   int count = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !PositionSelectByTicket(ticket))
         continue;
      if(PositionGetString(POSITION_SYMBOL) == symbol && PositionGetInteger(POSITION_MAGIC) == magic)
         count++;
   }
   return count;
}

class CStrategyBase
{
protected:
   string m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   bool m_enabled;
   double m_pip_size;
   datetime m_last_bar;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      m_symbol = symbol;
      m_timeframe = timeframe;
      m_enabled = enabled;
      m_pip_size = pip_size;
      m_last_bar = 0;
      return true;
   }

   bool Enabled() const
   {
      return m_enabled;
   }

   virtual bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      return false;
   }
};
