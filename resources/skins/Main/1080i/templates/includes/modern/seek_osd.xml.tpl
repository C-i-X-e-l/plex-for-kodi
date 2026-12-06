<!-- Modern Video Player OSD (Floating & Docked Skins + Cover Art + Gradient Timeline) -->
{% with g = core.seek_geom & ca = core.overlay_cover_art %}
<control type="group" id="802">
    <!-- Top & Bottom OSD Chrome + Timeline -->
    <visible>[!String.IsEmpty(Window.Property(show.OSD)) | [String.IsEmpty(Window.Property(is_plextuary)) + Window.IsVisible(seekbar)] | !String.IsEmpty(Window.Property(button.seek))] + !Window.IsVisible(osdvideosettings) + !Window.IsVisible(osdaudiosettings) + !Window.IsVisible(osdsubtitlesettings) + !Window.IsVisible(subtitlesearch) + !Window.IsActive(playerprocessinfo) + !Window.IsActive(selectdialog) + !Window.IsVisible(osdcmssettings)</visible>
    <animation effect="fade" time="200" delay="120" end="0">Hidden</animation>

    <!-- Soft Cinematic Top & Bottom Edge Scrims -->
    <control type="image">
        <posx>0</posx>
        <posy>0</posy>
        <width>1920</width>
        <height>{{ vscale(200) }}</height>
        <texture>script.plex/modern/scrims/top-scrim.png</texture>
        <colordiffuse>{{ theme.colors.scrim }}</colordiffuse>
    </control>
    <control type="image">
        <visible>String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))</visible>
        <posx>0</posx>
        <posy>{{ vscale(720) }}</posy>
        <width>1920</width>
        <height>{{ vscale(360) }}</height>
        <texture>script.plex/modern/scrims/bottom-scrim.png</texture>
        <colordiffuse>{{ theme.colors.scrim }}</colordiffuse>
    </control>

    <!-- TOP BAR / COMPACT PILL -->
    {% if theme.modern.floating_osd %}
    <control type="group">
        <posx>{% if theme.modern.compact_top_pill %}64{% else %}48{% endif %}</posx>
        <posy>{{ vscale(26) }}</posy>
        <control type="image">
            <posx>0</posx>
            <posy>0</posy>
            <width>{% if theme.modern.compact_top_pill %}1792{% else %}1824{% endif %}</width>
            <height>{{ vscale(94) }}</height>
            <texture border="28">{{ theme.modern.assets.osd_top_pill }}</texture>
        </control>
    </control>
    {% else %}
    <control type="image">
        <posx>0</posx>
        <posy>0</posy>
        <width>1920</width>
        <height>{{ vscale(124) }}</height>
        <texture border="28">{{ theme.modern.assets.osd_top_pill }}</texture>
    </control>
    {% endif %}

    <!-- Title + Clock -->
    <control type="group">
        <posx>0</posx>
        <posy>{{ vscale(42) }}</posy>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(is.show)) + String.IsEmpty(Window.Property(hide.title))</visible>
            <posx>88</posx>
            <posy>0</posy>
            <width>1420</width>
            <height>{{ vscale(60) }}</height>
            <font>font13</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <scroll>true</scroll>
            <scrollspeed>35</scrollspeed>
            <label>[B]$INFO[VideoPlayer.TVShowTitle][/B]$INFO[VideoPlayer.Title,  &#8226;  ]$INFO[VideoPlayer.Season,  &#8226;  S]$INFO[VideoPlayer.Episode,E]$INFO[Window.Property(ep.year),  &#8226;  ]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(is.show)) + !String.IsEmpty(Window.Property(hide.title))</visible>
            <posx>88</posx>
            <posy>0</posy>
            <width>1420</width>
            <height>{{ vscale(60) }}</height>
            <font>font13</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <scroll>true</scroll>
            <scrollspeed>35</scrollspeed>
            <label>[B]$INFO[VideoPlayer.TVShowTitle][/B]$INFO[VideoPlayer.Season,  &#8226;  S]$INFO[VideoPlayer.Episode,E]$INFO[Window.Property(ep.year),  &#8226;  ]</label>
        </control>
        <control type="label">
            <visible>String.IsEmpty(Window.Property(is.show))</visible>
            <posx>88</posx>
            <posy>0</posy>
            <width>1420</width>
            <height>{{ vscale(60) }}</height>
            <font>font13</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <scroll>true</scroll>
            <scrollspeed>35</scrollspeed>
            <label>[B]$INFO[VideoPlayer.Title][/B]$INFO[VideoPlayer.Year,  &#8226;  ]$INFO[Window.Property(info.play_method),  &#8226;  ]</label>
        </control>
        <control type="label">
            <posx>1832</posx>
            <posy>0</posy>
            <width>280</width>
            <height>{{ vscale(60) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>[B]$INFO[System.Time][/B]</label>
        </control>
    </control>

    <!-- Optional Overlay Cover Art floating above bottom OSD on the left -->
    {% if ca.show %}
    <control type="group">
        <visible>!String.IsEmpty(Window.Property(video.coverart)) + String.IsEmpty(Window.Property(show.chapters)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
        <posx>{{ g.bar_x }}</posx>
        <posy>{{ g.bar_y|sub(ca.height)|sub(26)|vscale }}</posy>
        <control type="image">
            <posx>-14</posx>
            <posy>{{ vscale(-14) }}</posy>
            <width>{{ ca.width|add(28) }}</width>
            <height>{{ ca.height|add(28)|vscale }}</height>
            <texture border="42">script.plex/drop-shadow.png</texture>
        </control>
        <control type="image">
            <posx>0</posx>
            <posy>0</posy>
            <width>{{ ca.width }}</width>
            <height>{{ ca.height|vscale }}</height>
            <aspectratio>scale</aspectratio>
            <texture diffuse="{{ theme.modern.masks.coverart }}" background="true">$INFO[Window.Property(video.coverart)]</texture>
        </control>
    </control>
    {% endif %}

    <!-- BOTTOM FLOATING OR DOCKED OSD SURFACE PANEL -->
    <control type="group">
        <visible>String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))</visible>
        {% if theme.modern.floating_osd %}
        <control type="image">
            <posx>48</posx>
            <posy>{{ vscale(832) }}</posy>
            <width>1824</width>
            <height>{{ vscale(222) }}</height>
            <texture border="36">{{ theme.modern.assets.osd_panel }}</texture>
        </control>
        {% else %}
        <control type="image">
            <posx>0</posx>
            <posy>{{ vscale(848) }}</posy>
            <width>1920</width>
            <height>{{ vscale(232) }}</height>
            <texture border="36">{{ theme.modern.assets.osd_panel }}</texture>
        </control>
        {% endif %}
    </control>

    <!-- ELAPSED, REMAINING & FINISH TIMES -->
    <control type="group">
        <posx>0</posx>
        <posy>{{ g.bar_y|add(38)|vscale }}</posy>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x }}</posx>
            <posy>0</posy>
            <width>400</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>$INFO[Player.Time($INFO[Window.Property(time.fmt)])]</label>
        </control>
        <control type="label">
            <visible>String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x }}</posx>
            <posy>0</posy>
            <width>400</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>$INFO[Window.Property(time.current)]</label>
        </control>
        <control type="label">
            <visible>Player.IsTempo</visible>
            <posx>{{ g.bar_x }}</posx>
            <posy>{{ vscale(36) }}</posy>
            <width>300</width>
            <height>{{ vscale(34) }}</height>
            <font>font10</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.accent }}</textcolor>
            <label>$INFO[Player.PlaySpeed]x</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x|add(g.bar_width) }}</posx>
            <posy>0</posy>
            <width>460</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>-$INFO[Player.TimeRemaining($INFO[Window.Property(time.fmt)])]$INFO[Window.Property(time.add)]</label>
        </control>
        <control type="label">
            <visible>String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x|add(g.bar_width) }}</posx>
            <posy>0</posy>
            <width>460</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>-$INFO[Window.Property(time.left)]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(media.show_ends)) + !String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x|add(g.bar_width) }}</posx>
            <posy>{{ vscale(38) }}</posy>
            <width>460</width>
            <height>{{ vscale(34) }}</height>
            <font>font10</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(time.ends_label)] $INFO[Player.FinishTime($INFO[Window.Property(time.fmt.ends)])]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(media.show_ends)) + String.IsEmpty(Window.Property(direct.play)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>{{ g.bar_x|add(g.bar_width) }}</posx>
            <posy>{{ vscale(38) }}</posy>
            <width>460</width>
            <height>{{ vscale(34) }}</height>
            <font>font10</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(time.ends_label)] $INFO[Window.Property(time.end)]</label>
        </control>
    </control>

    <!-- GRADIENT TIMELINE & BUFFER BAR (IDs 206, 201, 200) -->
    <control type="group">
        <posx>{{ g.bar_x }}</posx>
        <posy>{{ g.bar_y|add(14)|vscale }}</posy>
        <control type="image">
            <visible>String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))</visible>
            <posx>0</posx>
            <posy>0</posy>
            <width>{{ g.bar_width }}</width>
            <height>{{ vscale(theme.modern.timeline_height) }}</height>
            <texture border="6">{{ theme.modern.assets.timeline_track }}</texture>
        </control>
        <control type="image" id="206">
            <visible>!String.IsEmpty(Window.Property(show.buffer)) + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>0</posx>
            <posy>0</posy>
            <width>1</width>
            <height>{{ vscale(theme.modern.timeline_height) }}</height>
            <texture border="4">script.plex/white-square-rounded-4r.png</texture>
            <colordiffuse>{{ theme.colors.osd_buffer }}</colordiffuse>
        </control>
        <control type="image" id="201">
            <visible>String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))</visible>
            <posx>0</posx>
            <posy>0</posy>
            <width>1</width>
            <height>{{ vscale(theme.modern.timeline_height) }}</height>
            <texture>{{ theme.modern.assets.timeline_fill }}</texture>
        </control>
        <control type="image" id="200">
            <visible>[Control.HasFocus(100) | !String.IsEmpty(Window.Property(button.seek))] + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
            <posx>0</posx>
            <posy>0</posy>
            <width>1</width>
            <height>{{ vscale(theme.modern.timeline_height) }}</height>
            <texture border="4">script.plex/white-square-rounded-4r.png</texture>
            <colordiffuse>{{ theme.colors.osd_seek }}</colordiffuse>
        </control>
    </control>
</control>

<!-- Fullscreen Click Catcher when OSD is hidden (ID 800) -->
<control type="button" id="800">
    <visible allowhiddenfocus="true">String.IsEmpty(Window.Property(show.OSD))</visible>
    <posx>0</posx>
    <posy>0</posy>
    <width>1920</width>
    <height>1080</height>
    <texturefocus>-</texturefocus>
    <texturenofocus>-</texturenofocus>
    <label> </label>
    <onclick condition="String.IsEmpty(Window.Property(button.seek)) + String.IsEmpty(Window.Property(marker.countdown)) + !String.IsEmpty(Window.Property(mouse.mode))">SetProperty(show.OSD,1)</onclick>
</control>

<!-- BIF SCRUB PREVIEW (ID 300) -->
<control type="group" id="300">
    <visible>!String.IsEmpty(Window.Property(has.bif)) + !String.IsEmpty(Window.Property(bif.image)) + String.IsEmpty(Window.Property(show.chapters)) + [Control.HasFocus(100) | Control.HasFocus(501) | !String.IsEmpty(Window.Property(button.seek))] + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
    <animation effect="fade" time="100" delay="80" end="100">Visible</animation>
    <posx>{{ g.bar_x }}</posx>
    <posy>{{ vscale(g.bif_y) }}</posy>
    <control type="image">
        <posx>-14</posx>
        <posy>{{ vscale(-14) }}</posy>
        <width>352</width>
        <height>{{ vscale(212) }}</height>
        <texture border="32">{{ theme.modern.assets.dialog_panel }}</texture>
    </control>
    <control type="image">
        <posx>2</posx>
        <posy>2</posy>
        <width>320</width>
        <height>{{ vscale(180) }}</height>
        <fadetime>10</fadetime>
        <texture diffuse="{{ theme.modern.masks.ar16x9 }}">$INFO[Window.Property(bif.image)]</texture>
        <aspectratio>scale</aspectratio>
    </control>
</control>

<!-- INTERACTIVE OSD BUTTONS & TIMELINE HIT AREA (ID 801) -->
<control type="group" id="801">
    <visible>!String.IsEmpty(Window.Property(show.OSD)) + !Window.IsVisible(osdvideosettings) + !Window.IsVisible(osdaudiosettings) + !Window.IsVisible(osdsubtitlesettings) + !Window.IsVisible(subtitlesearch) + !Window.IsActive(playerprocessinfo) + !Window.IsActive(selectdialog) + !Window.IsVisible(osdcmssettings)</visible>
    <animation effect="fade" time="200" delay="120" end="0">Hidden</animation>

    <!-- Synchronized visual pill layer behind button grouplist 400.
         Kept separate so every button inside grouplist 400 stays a direct child
         (wrapping buttons in anonymous groups breaks Kodi grouplist Left/Right navigation). -->
    <control type="grouplist">
        <posx>360</posx>
        <posy>{{ g.bar_y|add(46)|vscale }}</posy>
        <width>1200</width>
        <height>{{ vscale(116) }}</height>
        <align>center</align>
        <itemgap>-32</itemgap>
        <orientation>horizontal</orientation>
        <usecontrolcoords>true</usecontrolcoords>

        <!-- Repeat pill (401) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(nav.repeat))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(401)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(401)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- Shuffle pill (402 / 422) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(has.playlist)) + !String.IsEmpty(Window.Property(nav.shuffle))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(402)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(402)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>
        <control type="group">
            <visible>String.IsEmpty(Window.Property(has.playlist)) + !String.IsEmpty(Window.Property(nav.shuffle))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24" colordiffuse="55FFFFFF">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
        </control>

        <!-- Settings pill (403) -->
        <control type="group">
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(403)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(403)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- Previous pill (404 / 424) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(404)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(404)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>
        <control type="group">
            <visible>String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24" colordiffuse="55FFFFFF">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
        </control>

        <!-- Skip Back pill (405) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(nav.ffwdrwd))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(405)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(405)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- Hero Play / Pause Disc pill (406) -->
        <control type="group">
            <animation effect="zoom" start="100" end="112" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="Control.HasFocus(406)">Conditional</animation>
            <animation effect="zoom" start="112" end="100" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="!Control.HasFocus(406)">Conditional</animation>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(406)</visible>
                <posx>20</posx><posy>{{ vscale(12) }}</posy><width>85</width><height>{{ vscale(77) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(406)</visible>
                <posx>16</posx><posy>{{ vscale(8) }}</posy><width>93</width><height>{{ vscale(85) }}</height>
                <texture border="32">{{ theme.modern.assets.osd_play_focus }}</texture>
            </control>
        </control>

        <!-- Stop pill (407) -->
        <control type="group">
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(407)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(407)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- Skip Forward pill (408) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(nav.ffwdrwd))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(408)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(408)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- Next pill (409 / 419) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(pq.hasnext)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(409)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(409)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>
        <control type="group">
            <visible>String.IsEmpty(Window.Property(pq.hasnext)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24" colordiffuse="55FFFFFF">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
        </control>

        <!-- Play Queue pill (410 / 430) -->
        <control type="group">
            <visible>[!String.IsEmpty(Window.Property(pq.hasnext)) | !String.IsEmpty(Window.Property(pq.hasprev))] + !String.IsEmpty(Window.Property(nav.playlist))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(410)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(410)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>
        <control type="group">
            <visible>String.IsEmpty(Window.Property(pq.hasnext)) + String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.playlist))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24" colordiffuse="55FFFFFF">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
        </control>

        <!-- Subtitles pill (412) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(nav.quick_subtitles))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(412)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(412)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>

        <!-- CoreELEC VS10 pill (413) -->
        <control type="group">
            <visible>!String.IsEmpty(Window.Property(nav.vs10))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="image">
                <visible>!Control.HasFocus(413)</visible>
                <posx>24</posx><posy>{{ vscale(18) }}</posy><width>77</width><height>{{ vscale(64) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
            </control>
            <control type="image">
                <visible>Control.HasFocus(413)</visible>
                <posx>20</posx><posy>{{ vscale(14) }}</posy><width>85</width><height>{{ vscale(72) }}</height>
                <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
            </control>
        </control>
    </control>

    <control type="grouplist" id="400">
        <defaultcontrol>406</defaultcontrol>
        <hitrect x="460" y="924" w="1000" h="88" />
        <posx>360</posx>
        <posy>{{ g.bar_y|add(46)|vscale }}</posy>
        <width>1200</width>
        <height>{{ vscale(116) }}</height>
        <align>center</align>
        <onup>100</onup>
        <itemgap>-32</itemgap>
        <orientation>horizontal</orientation>
        <scrolltime tween="quadratic" easing="out">180</scrolltime>
        <usecontrolcoords>true</usecontrolcoords>

        <!-- Repeat (421 / 401) -->
        <control type="group" id="421">
            <visible>!String.IsEmpty(Window.Property(nav.repeat))</visible>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="button" id="401">
                <hitrect x="24" y="18" w="77" h="64" />
                <posx>0</posx>
                <posy>0</posy>
                <width>125</width>
                <height>{{ vscale(101) }}</height>
                <onup>100</onup>
                <onright>402</onright>
                <onleft>413</onleft>
                <ondown>501</ondown>
                <texturefocus>-</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
            </control>
            <control type="group">
                <visible>!Control.HasFocus(401)</visible>
                <control type="image">
                    <visible>!Playlist.IsRepeatOne + !Playlist.IsRepeat + String.IsEmpty(Window.Property(pq.repeat))</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}repeat.png</texture>
                </control>
                <control type="image">
                    <visible>Playlist.IsRepeat | !String.IsEmpty(Window.Property(pq.repeat))</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.accent }}">{{ theme.assets.buttons.base }}repeat.png</texture>
                </control>
                <control type="image">
                    <visible>Playlist.IsRepeatOne | !String.IsEmpty(Window.Property(pq.repeat.one))</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.accent }}">{{ theme.assets.buttons.base }}repeat-one.png</texture>
                </control>
            </control>
            <control type="group">
                <visible>Control.HasFocus(401)</visible>
                <control type="image">
                    <visible>!Playlist.IsRepeatOne + String.IsEmpty(Window.Property(pq.repeat.one))</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}repeat{{ theme.assets.buttons.focusSuffix }}.png</texture>
                </control>
                <control type="image">
                    <visible>Playlist.IsRepeatOne | !String.IsEmpty(Window.Property(pq.repeat.one))</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}repeat-one{{ theme.assets.buttons.focusSuffix }}.png</texture>
                </control>
            </control>
        </control>

        <!-- Shuffle (402 / 422) -->
        <control type="togglebutton" id="402">
            <visible>!String.IsEmpty(Window.Property(has.playlist)) + !String.IsEmpty(Window.Property(nav.shuffle))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}shuffle{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}shuffle.png</texturenofocus>
            <usealttexture>!String.IsEmpty(Window.Property(pq.shuffled))</usealttexture>
            <alttexturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}shuffle{{ theme.assets.buttons.focusSuffix }}.png</alttexturefocus>
            <alttexturenofocus colordiffuse="{{ theme.colors.accent }}">{{ theme.assets.buttons.base }}shuffle.png</alttexturenofocus>
            <label> </label>
        </control>
        <control type="button" id="422">
            <enable>false</enable>
            <visible>String.IsEmpty(Window.Property(has.playlist)) + !String.IsEmpty(Window.Property(nav.shuffle))</visible>
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}shuffle{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}shuffle.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Settings (403) -->
        <control type="button" id="403">
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}settings{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}settings.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Previous (404 / 424) -->
        <control type="button" id="404">
            <visible>!String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus flipx="true" colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}next{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus flipx="true" colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}next.png</texturenofocus>
            <label> </label>
        </control>
        <control type="button" id="424">
            <enable>false</enable>
            <visible>String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus flipx="true" colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}next{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus flipx="true" colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}next.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Skip Back (405) -->
        <control type="button" id="405">
            <visible>!String.IsEmpty(Window.Property(nav.ffwdrwd))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus flipx="true" colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}skip-forward{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus flipx="true" colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}skip-forward.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Hero Play / Pause Disc (426 / 406) -->
        <control type="group" id="426">
            <animation effect="zoom" start="100" end="112" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="Control.HasFocus(406)">Conditional</animation>
            <animation effect="zoom" start="112" end="100" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="!Control.HasFocus(406)">Conditional</animation>
            <width>125</width>
            <height>{{ vscale(101) }}</height>
            <control type="button" id="406">
                <hitrect x="18" y="10" w="89" h="81" />
                <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                <onup>100</onup>
                <onright>407</onright>
                <onleft>405</onleft>
                <ondown>501</ondown>
                <texturefocus>-</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
                <onclick>PlayerControl(Play)</onclick>
            </control>
            <control type="group">
                <visible>!Control.HasFocus(406)</visible>
                <control type="image">
                    <visible>!Player.Paused + !Player.Forwarding + !Player.Rewinding</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.text }}">{{ theme.assets.buttons.base }}pause.png</texture>
                </control>
                <control type="image">
                    <visible>Player.Paused | Player.Forwarding | Player.Rewinding</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.text }}">{{ theme.assets.buttons.base }}play.png</texture>
                </control>
            </control>
            <control type="group">
                <visible>Control.HasFocus(406)</visible>
                <control type="image">
                    <visible>!Player.Paused + !Player.Forwarding + !Player.Rewinding</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}pause{{ theme.assets.buttons.focusSuffix }}.png</texture>
                </control>
                <control type="image">
                    <visible>Player.Paused | Player.Forwarding | Player.Rewinding</visible>
                    <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
                    <texture colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}play{{ theme.assets.buttons.focusSuffix }}.png</texture>
                </control>
            </control>
        </control>

        <!-- Stop (407) -->
        <control type="button" id="407">
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}stop{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}stop.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Skip Forward (408) -->
        <control type="button" id="408">
            <visible>!String.IsEmpty(Window.Property(nav.ffwdrwd))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}skip-forward{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}skip-forward.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Next (409 / 419) -->
        <control type="button" id="409">
            <visible>!String.IsEmpty(Window.Property(pq.hasnext)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}next{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}next.png</texturenofocus>
            <label> </label>
        </control>
        <control type="button" id="419">
            <enable>false</enable>
            <visible>String.IsEmpty(Window.Property(pq.hasnext)) + !String.IsEmpty(Window.Property(nav.prevnext))</visible>
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}next{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}next.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Play Queue (410 / 430) -->
        <control type="button" id="410">
            <visible>[!String.IsEmpty(Window.Property(pq.hasnext)) | !String.IsEmpty(Window.Property(pq.hasprev))] + !String.IsEmpty(Window.Property(nav.playlist))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}pqueue{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}pqueue.png</texturenofocus>
            <label> </label>
        </control>
        <control type="button" id="430">
            <enable>false</enable>
            <visible>String.IsEmpty(Window.Property(pq.hasnext)) + String.IsEmpty(Window.Property(pq.hasprev)) + !String.IsEmpty(Window.Property(nav.playlist))</visible>
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}pqueue{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="40FFFFFF">{{ theme.assets.buttons.base }}pqueue.png</texturenofocus>
            <label> </label>
        </control>

        <!-- Subtitles Quick-Actions (412) -->
        <control type="button" id="412">
            <visible>!String.IsEmpty(Window.Property(nav.quick_subtitles))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}subtitle{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}subtitle.png</texturenofocus>
            <label> </label>
        </control>

        <!-- CoreELEC VS10 Mode (413) -->
        <control type="button" id="413">
            <visible>!String.IsEmpty(Window.Property(nav.vs10))</visible>
            <hitrect x="24" y="18" w="77" h="64" />
            <posx>0</posx><posy>0</posy><width>125</width><height>{{ vscale(101) }}</height>
            <ondown>501</ondown>
            <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">script.plex/buttons/player/modern/vs10.png</texturefocus>
            <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">script.plex/buttons/player/modern/vs10.png</texturenofocus>
            <label> </label>
        </control>
    </control>

    <!-- Subtle Chapters Hint below OSD buttons (when video has chapters and strip is collapsed) -->
    <control type="grouplist">
        <visible>!String.IsEmpty(Window.Property(has.chapters)) + String.IsEmpty(Window.Property(show.chapters))</visible>
        <animation effect="fade" start="0" end="100" time="160" reversible="true">VisibleChange</animation>
        <posx>660</posx>
        <posy>{{ g.bar_y|add(150)|vscale }}</posy>
        <width>600</width>
        <height>{{ vscale(28) }}</height>
        <align>center</align>
        <itemgap>10</itemgap>
        <orientation>horizontal</orientation>
        <usecontrolcoords>true</usecontrolcoords>
        <control type="image">
            <posy>{{ vscale(8) }}</posy>
            <width>18</width>
            <height>{{ vscale(12) }}</height>
            <aspectratio>keep</aspectratio>
            <texture colordiffuse="{{ theme.colors.accent }}">script.plex/indicators/arrow-down.png</texture>
        </control>
        <control type="label">
            <width>auto</width>
            <height>{{ vscale(28) }}</height>
            <font>font10</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(chapters.label)]</label>
        </control>
    </control>

    <!-- Focusable Timeline Scrub Button (ID 100) -->
    <control type="group">
        <posx>{{ g.bar_x }}</posx>
        <posy>{{ g.bar_y|add(14)|vscale }}</posy>
        <control type="button" id="100">
            <hitrect x="0" y="-18" w="{{ g.bar_width }}" h="48" />
            <posx>0</posx>
            <posy>0</posy>
            <width>{{ g.bar_width }}</width>
            <height>{{ vscale(14) }}</height>
            <onup>501</onup>
            <ondown>400</ondown>
            <texturefocus>-</texturefocus>
            <texturenofocus>-</texturenofocus>
        </control>
    </control>

    <!-- BIG SEEK & CHAPTERS STRIP (IDs 500 / 501) -->
    <control type="group" id="500">
        <animation effect="slide" time="100" start="0,0" end="0,{{ vscale(16) }}" reversible="true" condition="Control.HasFocus(501) + String.IsEmpty(Window.Property(has.chapters))">Conditional</animation>
        <animation effect="slide" time="120" start="0,0" end="0,{{ vscale(-46) }}" reversible="true" condition="Control.HasFocus(501) + !String.IsEmpty(Window.Property(has.chapters)) + !String.IsEmpty(Window.Property(show.chapters))">Conditional</animation>
        <visible>String.IsEmpty(Window.Property(mouse.mode)) + String.IsEmpty(Window.Property(hide.bigseek)) + [Control.HasFocus(501) | Control.HasFocus(100)] + [!String.IsEmpty(Window.Property(show.chapters)) | String.IsEmpty(Window.Property(has.chapters))]</visible>
        <posx>{{ g.big_seek_x }}</posx>
        <posy>{{ vscale(g.big_seek_y) }}</posy>
        <!-- Skinned Chapter Strip Container -->
        <control type="image">
            <posx>-24</posx>
            <posy>{{ vscale(-184) }}</posy>
            <width>{{ g.bar_width|add(64) }}</width>
            <height>{{ vscale(204) }}</height>
            <texture border="32">{{ theme.modern.assets.dialog_panel }}</texture>
            <visible>!String.IsEmpty(Window.Property(has.chapters))</visible>
        </control>
        <control type="label">
            <posx>24</posx>
            <posy>{{ vscale(-166) }}</posy>
            <width>auto</width>
            <height>{{ vscale(24) }}</height>
            <font>font10</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.accent }}</textcolor>
            <label>[B]$INFO[Window.Property(chapters.label)][/B]</label>
            <visible>!String.IsEmpty(Window.Property(has.chapters))</visible>
        </control>
        <control type="list" id="501">
            <hitrect x="-20" y="-20" w="10" h="10" />
            <posx>0</posx>
            <posy>0</posy>
            <width>{{ g.bar_width|add(16) }}</width>
            <height>{{ vscale(16) }}</height>
            <ondown>100</ondown>
            <onfocus>SetProperty(hide.bigseek,)</onfocus>
            <scrolltime>180</scrolltime>
            <orientation>horizontal</orientation>
            <preloaditems>4</preloaditems>
            <itemlayout width="150" condition="String.IsEmpty(Window.Property(has.chapters))">
                <control type="image">
                    <posx>0</posx><posy>0</posy><width>14</width><height>{{ vscale(14) }}</height>
                    <texture>script.plex/indicators/seek-selection-marker.png</texture>
                    <colordiffuse>{{ theme.colors.text_muted }}</colordiffuse>
                </control>
            </itemlayout>
            <focusedlayout width="150" condition="String.IsEmpty(Window.Property(has.chapters))">
                <control type="image">
                    <visible>!Control.HasFocus(501)</visible>
                    <posx>0</posx><posy>0</posy><width>14</width><height>{{ vscale(14) }}</height>
                    <texture>script.plex/indicators/seek-selection-marker.png</texture>
                    <colordiffuse>{{ theme.colors.text_muted }}</colordiffuse>
                </control>
                <control type="image">
                    <visible>Control.HasFocus(501)</visible>
                    <posx>0</posx><posy>0</posy><width>16</width><height>{{ vscale(16) }}</height>
                    <texture>script.plex/indicators/seek-selection-marker.png</texture>
                    <colordiffuse>{{ theme.colors.accent }}</colordiffuse>
                </control>
            </focusedlayout>
            <itemlayout width="218" condition="!String.IsEmpty(Window.Property(has.chapters))">
                <control type="group">
                    <control type="image">
                        <posx>24</posx><posy>0</posy><width>178</width><height>{{ vscale(100) }}</height>
                        <texture diffuse="{{ theme.modern.masks.ar16x9 }}">script.plex/thumb_fallbacks/movie16x9.png</texture>
                        <aspectratio>scale</aspectratio>
                        <colordiffuse>99FFFFFF</colordiffuse>
                    </control>
                    <control type="image">
                        <posx>24</posx><posy>0</posy><width>178</width><height>{{ vscale(100) }}</height>
                        <texture diffuse="{{ theme.modern.masks.ar16x9 }}">$INFO[ListItem.Thumb]</texture>
                        <aspectratio>scale</aspectratio>
                        <colordiffuse>CCFFFFFF</colordiffuse>
                    </control>
                    <control type="label">
                        <posx>24</posx><posy>{{ vscale(108) }}</posy><width>178</width><height>{{ vscale(24) }}</height>
                        <font>font10</font><align>left</align><aligny>center</aligny>
                        <textcolor>{{ theme.colors.text_muted }}</textcolor>
                        <label>$INFO[ListItem.Label]</label>
                    </control>
                </control>
            </itemlayout>
            <focusedlayout width="218" condition="!String.IsEmpty(Window.Property(has.chapters))">
                <control type="group">
                    <animation effect="slide" time="100" start="0,0" end="0,{{ vscale(-6) }}" reversible="true">Focus</animation>
                    <control type="image">
                        <visible>Control.HasFocus(501)</visible>
                        <posx>4</posx><posy>{{ vscale(-20) }}</posy><width>218</width><height>{{ vscale(140) }}</height>
                        <texture border="42">{{ theme.modern.assets.focus_frame }}</texture>
                    </control>
                    <control type="image">
                        <posx>24</posx><posy>0</posy><width>178</width><height>{{ vscale(100) }}</height>
                        <texture diffuse="{{ theme.modern.masks.ar16x9 }}">script.plex/thumb_fallbacks/movie16x9.png</texture>
                        <aspectratio>scale</aspectratio>
                    </control>
                    <control type="image">
                        <posx>24</posx><posy>0</posy><width>178</width><height>{{ vscale(100) }}</height>
                        <texture diffuse="{{ theme.modern.masks.ar16x9 }}">$INFO[ListItem.Thumb]</texture>
                        <aspectratio>scale</aspectratio>
                    </control>
                    <control type="label">
                        <posx>24</posx><posy>{{ vscale(108) }}</posy><width>178</width><height>{{ vscale(24) }}</height>
                        <font>font10</font><align>left</align><aligny>center</aligny>
                        <textcolor>{{ theme.colors.text }}</textcolor>
                        <label>[B]$INFO[ListItem.Label][/B]</label>
                    </control>
                </control>
            </focusedlayout>
        </control>
    </control>
</control>

<!-- TIMELINE SCRUBBING TIMESTAMP BUBBLE + GLOWING THUMB (IDs 202..205) -->
<control type="group" id="202">
    <visible>[Control.HasFocus(100) | Control.HasFocus(501) | !String.IsEmpty(Window.Property(button.seek))] + [String.IsEmpty(Window.Property(no.osd.hide_info)) | !String.IsEmpty(Window.Property(show.OSD))]</visible>
    <posx>{{ g.bar_x }}</posx>
    <posy>{{ vscale(g.selection_y) }}</posy>
    <!-- Glowing Scrubber Thumb riding directly on the timeline -->
    <control type="image">
        <posx>-18</posx>
        <posy>{{ g.bar_y|sub(g.selection_y)|vscale }}</posy>
        <width>36</width>
        <height>{{ vscale(36) }}</height>
        <texture>{{ theme.modern.assets.timeline_thumb }}</texture>
    </control>
    <control type="group" id="203">
        <posx>-50</posx>
        <posy>0</posy>
        <control type="image" id="204">
            <animation effect="fade" time="100" delay="60" end="100">Visible</animation>
            <posx>0</posx>
            <posy>0</posy>
            <width>101</width>
            <height>{{ vscale(38) }}</height>
            <texture border="22">{{ theme.modern.assets.chip_idle }}</texture>
        </control>
        <control type="label" id="205">
            <posx>0</posx>
            <posy>0</posy>
            <width>101</width>
            <height>{{ vscale(38) }}</height>
            <font>font10</font>
            <align>center</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>[B]$INFO[Window.Property(time.selection)][/B]</label>
        </control>
    </control>
</control>

<!-- SKIP INTRO / SKIP CREDITS COUNTDOWN PILL (IDs 790 / 791) -->
<control type="grouplist" id="790">
    <visible>!String.IsEmpty(Window.Property(initialized))</visible>
    <right>64</right>
    <top>{{ vscale(748) }}</top>
    <width>1600</width>
    <height>{{ vscale(88) }}</height>
    <align>right</align>
    <orientation>horizontal</orientation>
    <control type="button" id="791">
        <visible>[!String.IsEmpty(Window.Property(show.markerSkip)) + String.IsEmpty(Window.Property(show.markerSkip_OSDOnly))] | [!String.IsEmpty(Window.Property(show.markerSkip_OSDOnly)) + !String.IsEmpty(Window.Property(show.OSD))]</visible>
        <animation effect="zoom" start="100" end="106" time="100" center="auto" reversible="false">Focus</animation>
        <animation effect="zoom" start="106" end="100" time="100" center="auto" reversible="false">UnFocus</animation>
        <animation type="Conditional" condition="String.IsEmpty(Window.Property(show.OSD)) + !Window.IsVisible(seekbar)" reversible="false">
            <effect type="slide" end="0,120" time="120" delay="80"></effect>
        </animation>
        <width min="220">auto</width>
        <height>{{ vscale(72) }}</height>
        <align>center</align>
        <aligny>center</aligny>
        <right>0</right>
        <top>0</top>
        <font>font12</font>
        <texturefocus border="22">{{ theme.modern.assets.chip_focus }}</texturefocus>
        <texturenofocus border="22">{{ theme.modern.assets.chip_idle }}</texturenofocus>
        <textoffsetx>38</textoffsetx>
        <textcolor>{{ theme.colors.text }}</textcolor>
        <focusedcolor>{{ theme.colors.text_on_accent }}</focusedcolor>
        <label>[B]$INFO[Window.Property(skipMarkerName)][/B]</label>
    </control>
</control>

{% include "includes/modern/info_card.xml.tpl" %}
{% endwith %}
