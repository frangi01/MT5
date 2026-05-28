//+------------------------------------------------------------------+
//| Filters.mqh                                                      |
//| Filtri comuni: spread, sessione e pausa news manuale.            |
//+------------------------------------------------------------------+
#property strict

class CScalperFilters
{
private:
   string m_symbol;
   double m_pip_size;
   int m_max_spread_points;
   bool m_use_session;
   int m_session_start;
   int m_session_end;
   bool m_use_news_pause;
   int m_news_before;
   int m_news_after;
   string m_manual_news_times;

   bool IsInsideSession() const
   {
      if(!m_use_session)
         return true;

      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);

      if(m_session_start == m_session_end)
         return true;
      if(m_session_start < m_session_end)
         return (dt.hour >= m_session_start && dt.hour < m_session_end);
      return (dt.hour >= m_session_start || dt.hour < m_session_end);
   }

   bool IsInsideManualNewsPause() const
   {
      if(!m_use_news_pause || StringLen(m_manual_news_times) == 0)
         return false;

      string parts[];
      int total = StringSplit(m_manual_news_times, ';', parts);
      datetime now = TimeCurrent();

      for(int i = 0; i < total; i++)
      {
         string raw = parts[i];
         StringTrimLeft(raw);
         StringTrimRight(raw);
         if(StringLen(raw) == 0)
            continue;
         datetime news_time = StringToTime(raw);
         if(news_time <= 0)
            continue;
         datetime from = news_time - m_news_before * 60;
         datetime to = news_time + m_news_after * 60;
         if(now >= from && now <= to)
            return true;
      }
      return false;
   }

public:
   void Configure(const string symbol, const double pip_size, const int max_spread_points,
                  const bool use_session, const int session_start, const int session_end,
                  const bool use_news_pause, const int news_before, const int news_after,
                  const string manual_news_times)
   {
      m_symbol = symbol;
      m_pip_size = pip_size;
      m_max_spread_points = max_spread_points;
      m_use_session = use_session;
      m_session_start = session_start;
      m_session_end = session_end;
      m_use_news_pause = use_news_pause;
      m_news_before = news_before;
      m_news_after = news_after;
      m_manual_news_times = manual_news_times;
   }

   bool CanOpenNewTrade() const
   {
      long spread = SymbolInfoInteger(m_symbol, SYMBOL_SPREAD);
      if(spread > m_max_spread_points)
         return false;
      if(!IsInsideSession())
         return false;
      if(IsInsideManualNewsPause())
         return false;
      return true;
   }
};
