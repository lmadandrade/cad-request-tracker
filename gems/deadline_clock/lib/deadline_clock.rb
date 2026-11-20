# DeadlineClock / Version 0.1.0 - 20/11/2026 - Lucas Andrade
# works out when a ticket is due only counting working hours (mon to fri, 9 to 5)
# nights and weekends dont use up any time, bank holidays not handled yet
module DeadlineClock
  DAY_START = 9
  DAY_END = 17

  # start_time = when the ticket was raised, hours = working hours allowed
  # gives back the time the ticket is due
  def self.due_at(start_time, hours)
    raise ArgumentError, "hours must be more than 0" unless hours.positive?

    time = next_working_moment(start_time)
    minutes_left = hours * 60

    loop do
      end_of_day = at_hour(time, DAY_END)
      minutes_today = ((end_of_day - time) / 60).to_i

      # fits in today so we're done
      return time + (minutes_left * 60) if minutes_left <= minutes_today

      # use up the rest of today and carry on next working morning
      minutes_left -= minutes_today
      time = next_working_moment(end_of_day)
    end
  end

  # if the time is at night or on a weekend, jump to the next 9:00 on a weekday
  def self.next_working_moment(time)
    loop do
      if weekend?(time) || time.hour >= DAY_END
        time = at_hour(time + 86_400, DAY_START)
      elsif time.hour < DAY_START
        time = at_hour(time, DAY_START)
      else
        return time
      end
    end
  end

  # same day as the time given but at a set hour, eg 17:00
  def self.at_hour(time, hour)
    Time.new(time.year, time.month, time.day, hour, 0, 0, time.utc_offset)
  end

  def self.weekend?(time)
    time.saturday? || time.sunday?
  end

  # only due_at is meant to be used from outside the gem
  private_class_method :next_working_moment, :at_hour, :weekend?
end
