string ColoredBool(const string&in text, const bool value) {
    return (value ? "\\$0F0" : "\\$F00") + text;
}

string FormatSeconds(int seconds) {
    int minutes = seconds / 60;
    seconds %= 60;
    int hours = minutes / 60;
    minutes %= 60;
    int days = hours / 24;
    hours %= 24;
    int years = days / 365;
    days %= 365;

    if (years > 0) {
        return years + "y";
    }
    if (days > 0) {
        return days + "d";
    }
    if (hours > 0) {
        return hours + "h";
    }
    if (minutes > 0) {
        return minutes + "m";
    }
    return seconds + "s";
}

bool InMap() {
    auto App = cast<CTrackMania>(GetApp());

    return true
        and App.RootMap !is null
        and App.CurrentPlayground !is null
        and App.Editor is null
    ;
}

string StrWrap(const string&in str, const string&in wrapper = "'") {
    return wrapper + str + wrapper;
}
