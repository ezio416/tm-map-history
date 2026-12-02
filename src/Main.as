const string  PLUGIN_COLOR = "\\$0af";
const string  PLUGIN_ICON  = Icons::ClockO;
Meta::Plugin@ PLUGIN_META  = Meta::ExecutingPlugin();
const string  PLUGIN_TITLE = PLUGIN_COLOR + PLUGIN_ICON + "\\$g " + PLUGIN_META.Name;
const vec4    ROW_BG_ALT   = vec4(vec3(), 0.5f);

bool g_styleMapNames = true;

void Main() {
    Database::MigrateFromJsonAsync();
    Database::LoadAsync();
    GetFavoritesAsync();

    auto App = cast<CTrackMania>(GetApp());

    bool inMap = false;
    bool wasInMap = false;

    while (true) {
        yield();

        inMap = InMap();

        if (wasInMap != inMap) {
            wasInMap = inMap;

            if (inMap) {
                Map@ map;

                mapsByUid.Get(App.RootMap.EdChallengeId, @map);

                if (map is null) {
                    @map = Map(App.RootMap);
                    maps.InsertLast(@map);
                    mapsByUid.Set(map.uid, @map);
                } else {
                    maps.RemoveAt(maps.FindByRef(map));
                    maps.InsertLast(@map);

                    if (map.timestamp > 0) {  // TODO make setting
                        UI::ShowNotification(
                            PLUGIN_TITLE,
                            Time::FormatString("You last played this map on %F at %T", map.timestamp)
                        );
                    }
                }

                map.GetInfoAsync();
                map.timestamp = Time::Stamp;
                map.ordinal = -1;
                map.source = MapSource::Plugin;
                Database::Add(map);
            }
        }
    }
}

void Render() {
    if (false
        or !S_Enabled
        or (true
            and S_HideWithGame
            and !UI::IsGameUIVisible()
        )
        or (true
            and S_HideWithOP
            and !UI::IsOverlayShown()
        )
    ) {
        return;
    }

    if (UI::Begin(PLUGIN_TITLE + "###main-" + PLUGIN_META.ID, S_Enabled)) {
        RenderWindow();
    }
    UI::End();
}

void RenderMenu() {
    if (UI::MenuItem(PLUGIN_TITLE, "", S_Enabled)) {
        S_Enabled = !S_Enabled;
    }
}

void RenderWindow() {
    const int64 now   = Time::Stamp;
    const float scale = UI::GetScale();

    g_styleMapNames = UI::Checkbox("Styled Map Names", g_styleMapNames);

    if (!Database::S_LoadedReplays) {
        UI::BeginDisabled(Database::loadingReplays);
        UI::SameLine();
        if (UI::Button(Icons::Refresh + (Database::loadingReplays
            ? " Checking Replays Folder..."
            : " Check Replays Folder (may take a long time)"
        ))) {
            startnew(Database::LoadFromReplaysAsync);
        }
        UI::EndDisabled();

        if (Database::loadingReplays) {
            UI::SameLine();
            UI::Text("(button will hide itself when done, check log for progress)");
        }
    }

    UI::SeparatorText("Maps: " + maps.Length);

    if (UI::BeginTable("##table-maps", 3, UI::TableFlags::RowBg | UI::TableFlags::ScrollY)) {
        UI::PushStyleColor(UI::Col::TableRowBgAlt, ROW_BG_ALT);

        UI::TableSetupScrollFreeze(0, 1);
        UI::TableSetupColumn("Name");
        UI::TableSetupColumn("Last Played", UI::TableColumnFlags::WidthFixed, scale * 220.0f);
        UI::TableSetupColumn("Actions",     UI::TableColumnFlags::WidthFixed, scale * 340.0f);
        UI::TableHeadersRow();

        UI::ListClipper clipper(maps.Length);
        while (clipper.Step()) {
            for (int i = clipper.DisplayStart; i < clipper.DisplayEnd; i++) {
                auto map = maps[maps.Length - 1 - i];
                UI::PushID(map);

                UI::TableNextRow();

                UI::TableNextColumn();
                UI::AlignTextToFramePadding();
                UI::Text(g_styleMapNames ? map.nameColored : map.nameStripped);

                UI::TableNextColumn();
                UI::AlignTextToFramePadding();
                if (map.timestamp > 0) {
                    UI::Text(Time::FormatString("%F   %T", map.timestamp) + "   (" + FormatSeconds(now - map.timestamp) + " ago)");
                } else {
                    UI::Text("?");
                }

                UI::TableNextColumn();

                UI::BeginDisabled(gettingMapInfo);
                if (UI::Button(Icons::Refresh)) {
                    map.GetInfo();
                }
                UI::SetTooltip("get info");
                UI::EndDisabled();

                UI::SameLine();
                UI::BeginDisabled(!Permissions::PlayLocalMap());
                if (UI::Button(Icons::Play)) {
                    map.Play();
                }
                UI::SetTooltip("play");
                UI::EndDisabled();

                UI::SameLine();
                UI::BeginDisabled(!Permissions::OpenAdvancedMapEditor());
                if (UI::Button(Icons::Pencil)) {
                    map.Edit();
                }
                UI::SetTooltip("edit");
                UI::EndDisabled();

                UI::SameLine();
                if (UI::Button(Icons::Download)) {
                    map.Download();
                }
                UI::SetTooltip("download");

                UI::SameLine();
                if (UI::Button(Icons::Heartbeat)) {
                    map.OpenTmio();
                }
                UI::SetTooltip("trackmania.io");

                UI::SameLine();
                UI::BeginDisabled(map.tmxId == -1);
                if (UI::Button(Icons::Exchange)) {
                    map.OpenTmx();
                }
                UI::SetTooltip("trackmania.exchange");
                UI::EndDisabled();

                UI::SameLine();
                if (map.favorite) {
                    if (UI::Button(Icons::Heart)) {
                        map.RemoveFromFavorites();
                    }
                    UI::SetTooltip("remove from favorites");
                } else {
                    if (UI::Button(Icons::HeartO)) {
                        map.AddToFavorites();
                    }
                    UI::SetTooltip("add to favorites");
                }

                UI::SameLine();
                if (UI::Button(Icons::TrashO)) {
                    Database::Remove(map.uid);
                }
                UI::SetTooltip("remove");

                UI::PopID();
            }
        }

        UI::PopStyleColor();
        UI::EndTable();
    }
}
