<!-- Modern Collapsible Left Navigation Rail -->
{% with sb_x = theme.modern.sidebar_x & sb_y = theme.modern.sidebar_y & sb_h = theme.modern.sidebar_h %}
<control type="group">
    <visible>String.IsEmpty(Window.Property(search.dialog))</visible>

    <!-- Soft left scrim behind expanded sidebar -->
    <control type="image">
        <visible>ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)</visible>
        <animation effect="fade" start="0" end="100" time="160" reversible="true">VisibleChange</animation>
        <posx>0</posx>
        <posy>0</posy>
        <width>520</width>
        <height>1080</height>
        <texture>script.plex/modern/scrims/sidebar-scrim.png</texture>
        <colordiffuse>{{ theme.colors.scrim }}</colordiffuse>
    </control>

    <!-- Collapsed 100px rail capsule -->
    <control type="image">
        <visible>!ControlGroup(100).HasFocus(0) + !ControlGroup(200).HasFocus(0)</visible>
        <animation effect="fade" start="0" end="100" time="150" reversible="true">VisibleChange</animation>
        <posx>{{ sb_x }}</posx>
        <posy>{{ vscale(sb_y) }}</posy>
        <width>100</width>
        <height>{{ vscale(sb_h) }}</height>
        <texture border="36">{{ theme.modern.assets.sidebar_panel }}</texture>
    </control>

    <!-- Expanded 356px rail panel -->
    <control type="image">
        <visible>ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)</visible>
        <animation effect="fade" start="0" end="100" time="150" reversible="true">VisibleChange</animation>
        <posx>{{ sb_x }}</posx>
        <posy>{{ vscale(sb_y) }}</posy>
        <width>356</width>
        <height>{{ vscale(sb_h) }}</height>
        <texture border="36">{{ theme.modern.assets.sidebar_panel }}</texture>
    </control>

    <!-- Vertical Sections List Group (ID 100 / 101) -->
    <control type="group" id="100">
        <posx>{{ sb_x }}</posx>
        <posy>{% if core.sidebar_search_top %}{{ sb_y|add(94)|vscale }}{% else %}{{ sb_y|add(20)|vscale }}{% endif %}</posy>
        <width>356</width>
        <height>{{ vscale(666) }}</height>

        <control type="list" id="101">
            <posx>0</posx>
            <posy>0</posy>
            <width>356</width>
            <height>{{ vscale(666) }}</height>
            {% if core.sidebar_search_top %}
            <onup>203</onup>
            <ondown condition="!Player.HasAudio | !String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">201</ondown>
            <ondown condition="Player.HasAudio + String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">204</ondown>
            {% else %}
            <onup>noop</onup>
            <ondown>203</ondown>
            {% endif %}
            <onright>400</onright>
            <onleft>noop</onleft>
            <scrolltime>160</scrolltime>
            <orientation>vertical</orientation>
            <pagecontrol>102</pagecontrol>

            <!-- SECTION ITEM LAYOUT -->
            <itemlayout height="{{ vscale(74) }}">
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(item))</visible>
                    <!-- Icon -->
                    <control type="image">
                        <visible>String.IsEmpty(ListItem.Property(is.home))</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_icon }}">$INFO[ListItem.Thumb]</texture>
                        <aspectratio>keep</aspectratio>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.home))</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_icon }}">script.plex/home/type/home.png</texture>
                        <aspectratio>keep</aspectratio>
                    </control>
                    <!-- Path mapping dot -->
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.mapped)) + String.IsEmpty(ListItem.Property(is.mapped.broken))</visible>
                        <posx>68</posx>
                        <posy>{{ vscale(16) }}</posy>
                        <width>8</width>
                        <height>{{ vscale(8) }}</height>
                        <texture>script.plex/white-square-rounded-4r.png</texture>
                        <colordiffuse>{{ theme.colors.accent }}</colordiffuse>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.mapped.broken))</visible>
                        <posx>68</posx>
                        <posy>{{ vscale(16) }}</posy>
                        <width>8</width>
                        <height>{{ vscale(8) }}</height>
                        <texture>script.plex/white-square-rounded-4r.png</texture>
                        <colordiffuse>FFFF4444</colordiffuse>
                    </control>
                    <!-- Label (only shown when sidebar expanded) -->
                    <control type="label">
                        <visible>ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)</visible>
                        <posx>90</posx>
                        <posy>{{ vscale(15) }}</posy>
                        <width>238</width>
                        <height>{{ vscale(44) }}</height>
                        <font>font12</font>
                        <align>left</align>
                        <aligny>center</aligny>
                        <scroll>false</scroll>
                        <textcolor>{{ theme.colors.sidebar_text_muted }}</textcolor>
                        <label>$INFO[ListItem.Label]</label>
                    </control>
                </control>
            </itemlayout>

            <!-- SECTION FOCUSED / ACTIVE LAYOUT -->
            <focusedlayout height="{{ vscale(74) }}">
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(item))</visible>

                    <!-- Collapsed active icon pill (shown when focus is in hubs) -->
                    <control type="image">
                        <visible>!ControlGroup(100).HasFocus(0) + !ControlGroup(200).HasFocus(0)</visible>
                        <posx>12</posx>
                        <posy>{{ vscale(4) }}</posy>
                        <width>76</width>
                        <height>{{ vscale(66) }}</height>
                        <texture border="24">{{ theme.modern.assets.sidebar_active }}</texture>
                    </control>

                    <!-- Expanded focused pill (when 101 has focus) -->
                    <control type="image">
                        <visible>Control.HasFocus(101) + String.IsEmpty(ListItem.Property(moving))</visible>
                        <posx>12</posx>
                        <posy>{{ vscale(4) }}</posy>
                        <width>332</width>
                        <height>{{ vscale(66) }}</height>
                        <texture border="24">{{ theme.modern.assets.sidebar_active }}</texture>
                    </control>

                    <!-- Expanded moving indicator -->
                    <control type="image">
                        <visible>Control.HasFocus(101) + !String.IsEmpty(ListItem.Property(moving))</visible>
                        <posx>12</posx>
                        <posy>{{ vscale(4) }}</posy>
                        <width>332</width>
                        <height>{{ vscale(66) }}</height>
                        <texture border="24" colordiffuse="88FFFFFF">{{ theme.modern.assets.sidebar_selected }}</texture>
                    </control>

                    <!-- Expanded selected-but-unfocused pill (when 203/201/202 has focus) -->
                    <control type="image">
                        <visible>!Control.HasFocus(101) + ControlGroup(200).HasFocus(0)</visible>
                        <posx>12</posx>
                        <posy>{{ vscale(4) }}</posy>
                        <width>332</width>
                        <height>{{ vscale(66) }}</height>
                        <texture border="24">{{ theme.modern.assets.sidebar_selected }}</texture>
                    </control>

                    <!-- Active Icon (inverted foreground on bright pills when active) -->
                    <control type="image">
                        <visible>String.IsEmpty(ListItem.Property(is.home)) + [Control.HasFocus(101) | !ControlGroup(200).HasFocus(0)]</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_icon_active }}">$INFO[ListItem.Thumb]</texture>
                        <aspectratio>keep</aspectratio>
                    </control>
                    <control type="image">
                        <visible>String.IsEmpty(ListItem.Property(is.home)) + !Control.HasFocus(101) + ControlGroup(200).HasFocus(0)</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_text }}">$INFO[ListItem.Thumb]</texture>
                        <aspectratio>keep</aspectratio>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.home)) + [Control.HasFocus(101) | !ControlGroup(200).HasFocus(0)]</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_icon_active }}">script.plex/home/type/home.png</texture>
                        <aspectratio>keep</aspectratio>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.home)) + !Control.HasFocus(101) + ControlGroup(200).HasFocus(0)</visible>
                        <posx>32</posx>
                        <posy>{{ vscale(19) }}</posy>
                        <width>36</width>
                        <height>{{ vscale(36) }}</height>
                        <texture colordiffuse="{{ theme.colors.sidebar_text }}">script.plex/home/type/home.png</texture>
                        <aspectratio>keep</aspectratio>
                    </control>

                    <!-- Path mapping dot -->
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.mapped)) + String.IsEmpty(ListItem.Property(is.mapped.broken))</visible>
                        <posx>68</posx>
                        <posy>{{ vscale(16) }}</posy>
                        <width>8</width>
                        <height>{{ vscale(8) }}</height>
                        <texture>script.plex/white-square-rounded-4r.png</texture>
                        <colordiffuse>{{ theme.colors.sidebar_icon_active }}</colordiffuse>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.mapped.broken))</visible>
                        <posx>68</posx>
                        <posy>{{ vscale(16) }}</posy>
                        <width>8</width>
                        <height>{{ vscale(8) }}</height>
                        <texture>script.plex/white-square-rounded-4r.png</texture>
                        <colordiffuse>FFFF4444</colordiffuse>
                    </control>

                    <!-- Expanded Label -->
                    <control type="label">
                        <visible>Control.HasFocus(101)</visible>
                        <posx>90</posx>
                        <posy>{{ vscale(15) }}</posy>
                        <width>238</width>
                        <height>{{ vscale(44) }}</height>
                        <font>font12</font>
                        <align>left</align>
                        <aligny>center</aligny>
                        <scroll>true</scroll>
                        <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                        <label>[B]$INFO[ListItem.Label][/B]</label>
                    </control>
                    <control type="label">
                        <visible>!Control.HasFocus(101) + ControlGroup(200).HasFocus(0)</visible>
                        <posx>90</posx>
                        <posy>{{ vscale(15) }}</posy>
                        <width>238</width>
                        <height>{{ vscale(44) }}</height>
                        <font>font12</font>
                        <align>left</align>
                        <aligny>center</aligny>
                        <scroll>false</scroll>
                        <textcolor>{{ theme.colors.sidebar_text }}</textcolor>
                        <label>[B]$INFO[ListItem.Label][/B]</label>
                    </control>
                </control>
            </focusedlayout>
        </control>
    </control>

    <!-- Options / Utility Controls Group (ID 200: Search 203, Audio 204, Server 201, User 202) -->
    <control type="group" id="200">
        <defaultcontrol always="false">203</defaultcontrol>
        <posx>{{ sb_x }}</posx>
        <posy>{{ vscale(sb_y) }}</posy>
        <width>356</width>
        <height>{{ vscale(sb_h) }}</height>

        <!-- SEARCH BUTTON (ID 203) -->
        <control type="group">
            <posx>0</posx>
            <posy>{% if core.sidebar_search_top %}{{ vscale(20) }}{% else %}{{ sb_h|sub(294)|vscale }}{% endif %}</posy>
            <control type="button" id="203">
                <posx>12</posx>
                <posy>0</posy>
                <width>332</width>
                <height>{{ vscale(66) }}</height>
                {% if core.sidebar_search_top %}
                <onup>noop</onup>
                <ondown>101</ondown>
                {% else %}
                <onup>101</onup>
                <ondown condition="!Player.HasAudio | !String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">201</ondown>
                <ondown condition="Player.HasAudio + String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">204</ondown>
                {% endif %}
                <onright>400</onright>
                <onleft>noop</onleft>
                <texturefocus border="24">{{ theme.modern.assets.sidebar_active }}</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
            </control>
            <control type="image">
                <visible>!Control.HasFocus(203)</visible>
                <posx>33</posx>
                <posy>{{ vscale(16) }}</posy>
                <width>34</width>
                <height>{{ vscale(34) }}</height>
                <texture colordiffuse="{{ theme.colors.sidebar_icon }}">script.plex/buttons/search.png</texture>
                <aspectratio>keep</aspectratio>
            </control>
            <control type="image">
                <visible>Control.HasFocus(203)</visible>
                <posx>33</posx>
                <posy>{{ vscale(16) }}</posy>
                <width>34</width>
                <height>{{ vscale(34) }}</height>
                <texture colordiffuse="{{ theme.colors.sidebar_icon_active }}">script.plex/buttons/search-focus.png</texture>
                <aspectratio>keep</aspectratio>
            </control>
            <control type="label">
                <visible>[ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)] + !Control.HasFocus(203)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>238</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_muted }}</textcolor>
                <label>$ADDON[script.plexmod 32430]</label>
            </control>
            <control type="label">
                <visible>Control.HasFocus(203)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>238</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                <label>[B]$ADDON[script.plexmod 32430][/B]</label>
            </control>
        </control>

        <!-- AUDIO MINI-PLAYER (ID 204) -->
        <control type="group">
            <visible>Player.HasAudio + String.IsEmpty(Window(10000).Property(script.plex.theme_playing))</visible>
            <posx>0</posx>
            <posy>{{ sb_h|sub(224)|vscale }}</posy>
            <control type="button" id="204">
                <visible>Player.HasAudio + String.IsEmpty(Window(10000).Property(script.plex.theme_playing))</visible>
                <posx>12</posx>
                <posy>0</posy>
                <width>332</width>
                <height>{{ vscale(68) }}</height>
                {% if core.sidebar_search_top %}<onup>101</onup>{% else %}<onup>203</onup>{% endif %}
                <ondown>201</ondown>
                <onright>400</onright>
                <texturefocus border="24">{{ theme.modern.assets.sidebar_active }}</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
            </control>
            <control type="image">
                <posx>31</posx>
                <posy>{{ vscale(15) }}</posy>
                <width>38</width>
                <height>{{ vscale(38) }}</height>
                <texture>$INFO[Player.Art(thumb)]</texture>
            </control>
            <control type="label">
                <visible>[ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)] + !Control.HasFocus(204)</visible>
                <posx>90</posx>
                <posy>{{ vscale(10) }}</posy>
                <width>236</width>
                <height>{{ vscale(24) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.sidebar_text }}</textcolor>
                <info>MusicPlayer.Title</info>
            </control>
            <control type="label">
                <visible>[ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)] + !Control.HasFocus(204)</visible>
                <posx>90</posx>
                <posy>{{ vscale(34) }}</posy>
                <width>236</width>
                <height>{{ vscale(22) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.sidebar_text_muted }}</textcolor>
                <info>MusicPlayer.Artist</info>
            </control>
            <control type="label">
                <visible>Control.HasFocus(204)</visible>
                <posx>90</posx>
                <posy>{{ vscale(10) }}</posy>
                <width>236</width>
                <height>{{ vscale(24) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                <info>MusicPlayer.Title</info>
            </control>
            <control type="label">
                <visible>Control.HasFocus(204)</visible>
                <posx>90</posx>
                <posy>{{ vscale(34) }}</posy>
                <width>236</width>
                <height>{{ vscale(22) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                <info>MusicPlayer.Artist</info>
            </control>
            <control type="progress">
                <visible>ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)</visible>
                <posx>90</posx>
                <posy>{{ vscale(58) }}</posy>
                <width>230</width>
                <height>{{ vscale(3) }}</height>
                <texturebg colordiffuse="40FFFFFF">script.plex/white-square-1px.png</texturebg>
                <lefttexture>-</lefttexture>
                <midtexture colordiffuse="{{ theme.colors.progress }}">script.plex/white-square-1px.png</midtexture>
                <righttexture>-</righttexture>
                <overlaytexture>-</overlaytexture>
                <info>Player.Progress</info>
            </control>
        </control>

        <!-- SERVER SWITCHER BUTTON (ID 201) + FLYOUT LIST (ID 260 / 800 / 261) -->
        <control type="group">
            <posx>0</posx>
            <posy>{{ sb_h|sub(152)|vscale }}</posy>
            <control type="button" id="201">
                <posx>12</posx>
                <posy>0</posy>
                <width>332</width>
                <height>{{ vscale(66) }}</height>
                <onup condition="Player.HasAudio + String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">204</onup>
                {% if core.sidebar_search_top %}
                <onup condition="!Player.HasAudio | !String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">101</onup>
                {% else %}
                <onup condition="!Player.HasAudio | !String.IsEmpty(Window(10000).Property(script.plex.theme_playing))">203</onup>
                {% endif %}
                <ondown>202</ondown>
                <onright>400</onright>
                <onleft>noop</onleft>
                <texturefocus border="24">{{ theme.modern.assets.sidebar_active }}</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
                <onunfocus condition="!String.IsEmpty(Window.Property(show.servers))">SetFocus(260)</onunfocus>
            </control>
            <control type="image">
                <posx>32</posx>
                <posy>{{ vscale(15) }}</posy>
                <width>36</width>
                <height>{{ vscale(36) }}</height>
                <texture>$INFO[Window.Property(server.icon)]</texture>
                <aspectratio>keep</aspectratio>
            </control>
            <control type="image">
                <visible>!String.IsEmpty(Window.Property(server.iconmod))</visible>
                <posx>24</posx>
                <posy>{{ vscale(39) }}</posy>
                <width>14</width>
                <height>{{ vscale(14) }}</height>
                <texture>$INFO[Window.Property(server.iconmod)]</texture>
            </control>
            <control type="image">
                <visible>!String.IsEmpty(Window.Property(server.iconmod2))</visible>
                <posx>24</posx>
                <posy>{{ vscale(17) }}</posy>
                <width>14</width>
                <height>{{ vscale(14) }}</height>
                <texture>$INFO[Window.Property(server.iconmod2)]</texture>
                <colordiffuse>FFEEEEEE</colordiffuse>
            </control>
            <control type="label">
                <visible>[ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)] + !Control.HasFocus(201)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>236</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_muted }}</textcolor>
                <label>$INFO[Window.Property(server.name)]</label>
            </control>
            <control type="label">
                <visible>Control.HasFocus(201)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>236</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                <label>[B]$INFO[Window.Property(server.name)][/B]</label>
            </control>

            <!-- Server Flyout List (opens to right of expanded rail) -->
            <control type="group">
                <visible>Control.HasFocus(260) | !String.IsEmpty(Window.Property(show.servers))</visible>
                <posx>368</posx>
                <posy>{{ vscale(-460) }}</posy>
                <control type="image" id="800">
                    <posx>-24</posx>
                    <posy>{{ vscale(-24) }}</posy>
                    <width>548</width>
                    <height>{{ vscale(146) }}</height>
                    <texture border="32">{{ theme.modern.assets.dialog_panel }}</texture>
                </control>
                <control type="list" id="260">
                    <hitrect x="0" y="-10" w="500" h="640" />
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>500</width>
                    <height>{{ vscale(640) }}</height>
                    <onleft>201</onleft>
                    <onright>201</onright>
                    <onunfocus>SetProperty(show.servers,)</onunfocus>
                    <scrolltime>180</scrolltime>
                    <orientation>vertical</orientation>
                    <pagecontrol>261</pagecontrol>
                    <itemlayout height="{{ vscale(100) }}">
                        <control type="group">
                            <visible>!String.IsEmpty(ListItem.Label2)</visible>
                            <control type="label">
                                <posx>20</posx>
                                <posy>{{ vscale(20) }}</posy>
                                <width>380</width>
                                <height>{{ vscale(35) }}</height>
                                <font>font12</font>
                                <align>left</align>
                                <aligny>center</aligny>
                                <textcolor>{{ theme.colors.text }}</textcolor>
                                <label>$INFO[ListItem.Label]</label>
                            </control>
                            <control type="label">
                                <posx>20</posx>
                                <posy>{{ vscale(52) }}</posy>
                                <width>380</width>
                                <height>{{ vscale(32) }}</height>
                                <font>font10</font>
                                <align>left</align>
                                <aligny>center</aligny>
                                <textcolor>{{ theme.colors.text_muted }}</textcolor>
                                <label>$INFO[ListItem.Label2]</label>
                            </control>
                        </control>
                        <control type="label">
                            <visible>String.IsEmpty(ListItem.Label2)</visible>
                            <posx>20</posx>
                            <posy>0</posy>
                            <width>380</width>
                            <height>{{ vscale(100) }}</height>
                            <font>font12</font>
                            <align>left</align>
                            <aligny>center</aligny>
                            <textcolor>{{ theme.colors.text }}</textcolor>
                            <label>$INFO[ListItem.Label]</label>
                        </control>
                        <control type="image">
                            <visible>!String.IsEmpty(ListItem.Property(current))</visible>
                            <posx>448</posx>
                            <posy>{{ vscale(38) }}</posy>
                            <width>30</width>
                            <height>{{ vscale(24) }}</height>
                            <texture colordiffuse="{{ theme.colors.accent }}">script.plex/home/device/check.png</texture>
                        </control>
                    </itemlayout>
                    <focusedlayout height="{{ vscale(100) }}">
                        <control type="image">
                            <posx>4</posx>
                            <posy>{{ vscale(8) }}</posy>
                            <width>492</width>
                            <height>{{ vscale(84) }}</height>
                            <texture border="24">{{ theme.modern.assets.sidebar_active }}</texture>
                        </control>
                        <control type="group">
                            <visible>!String.IsEmpty(ListItem.Label2)</visible>
                            <control type="label">
                                <posx>20</posx>
                                <posy>{{ vscale(20) }}</posy>
                                <width>380</width>
                                <height>{{ vscale(35) }}</height>
                                <font>font12</font>
                                <align>left</align>
                                <aligny>center</aligny>
                                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                                <label>[B]$INFO[ListItem.Label][/B]</label>
                            </control>
                            <control type="label">
                                <posx>20</posx>
                                <posy>{{ vscale(52) }}</posy>
                                <width>380</width>
                                <height>{{ vscale(32) }}</height>
                                <font>font10</font>
                                <align>left</align>
                                <aligny>center</aligny>
                                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                                <label>$INFO[ListItem.Label2]</label>
                            </control>
                        </control>
                        <control type="label">
                            <visible>String.IsEmpty(ListItem.Label2)</visible>
                            <posx>20</posx>
                            <posy>0</posy>
                            <width>380</width>
                            <height>{{ vscale(100) }}</height>
                            <font>font12</font>
                            <align>left</align>
                            <aligny>center</aligny>
                            <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                            <label>[B]$INFO[ListItem.Label][/B]</label>
                        </control>
                        <control type="image">
                            <visible>!String.IsEmpty(ListItem.Property(current))</visible>
                            <posx>448</posx>
                            <posy>{{ vscale(38) }}</posy>
                            <width>30</width>
                            <height>{{ vscale(24) }}</height>
                            <texture colordiffuse="{{ theme.colors.sidebar_icon_active }}">script.plex/home/device/check.png</texture>
                        </control>
                    </focusedlayout>
                </control>
                <control type="scrollbar" id="261">
                    <posx>492</posx>
                    <posy>{{ vscale(16) }}</posy>
                    <width>8</width>
                    <height>{{ vscale(608) }}</height>
                    <texturesliderbackground>-</texturesliderbackground>
                    <texturesliderbar colordiffuse="24FFFFFF" border="4">script.plex/white-square.png</texturesliderbar>
                    <texturesliderbarfocus colordiffuse="{{ theme.colors.accent }}" border="4">script.plex/white-square.png</texturesliderbarfocus>
                    <textureslidernib>-</textureslidernib>
                    <textureslidernibfocus>-</textureslidernibfocus>
                    <pulseonselect>false</pulseonselect>
                    <orientation>vertical</orientation>
                    <showonepage>false</showonepage>
                    <onleft>260</onleft>
                </control>
            </control>
        </control>

        <!-- USER PROFILE & SETTINGS BUTTON (ID 202) + FLYOUT LIST (ID 250 / 901 / 801) -->
        <control type="group">
            <posx>0</posx>
            <posy>{{ sb_h|sub(82)|vscale }}</posy>
            <control type="button" id="202">
                <posx>12</posx>
                <posy>0</posy>
                <width>332</width>
                <height>{{ vscale(66) }}</height>
                <onup>201</onup>
                <ondown>noop</ondown>
                <onright>400</onright>
                <onleft>noop</onleft>
                <texturefocus border="24">{{ theme.modern.assets.sidebar_active }}</texturefocus>
                <texturenofocus>-</texturenofocus>
                <label> </label>
                <onunfocus condition="!String.IsEmpty(Window.Property(show.options))">SetFocus(250)</onunfocus>
            </control>
            <control type="image">
                <posx>31</posx>
                <posy>{{ vscale(14) }}</posy>
                <width>38</width>
                <height>{{ vscale(38) }}</height>
                <texture diffuse="script.plex/home/avatar-diffuse.png" fallback="script.plex/gray-square.png">$INFO[Window.Property(user.avatar)]</texture>
            </control>
            <control type="label">
                <visible>String.IsEmpty(Window.Property(user.avatar))</visible>
                <posx>31</posx>
                <posy>{{ vscale(14) }}</posy>
                <width>38</width>
                <height>{{ vscale(38) }}</height>
                <font>font10</font>
                <align>center</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.text }}</textcolor>
                <label>[B]$INFO[Window.Property(user.avatar.letter)][/B]</label>
            </control>
            <control type="image">
                <visible>!String.IsEmpty(Window(10000).Property(script.plex.update_available))</visible>
                <posx>22</posx>
                <posy>{{ vscale(42) }}</posy>
                <width>16</width>
                <height>{{ vscale(14) }}</height>
                <texture>script.plex/home/device/update_small.png</texture>
                <colordiffuse>FF00CC00</colordiffuse>
            </control>
            <control type="label">
                <visible>[ControlGroup(100).HasFocus(0) | ControlGroup(200).HasFocus(0)] + !Control.HasFocus(202)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>236</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_muted }}</textcolor>
                <label>$INFO[Window.Property(user.name)]</label>
            </control>
            <control type="label">
                <visible>Control.HasFocus(202)</visible>
                <posx>90</posx>
                <posy>{{ vscale(11) }}</posy>
                <width>236</width>
                <height>{{ vscale(44) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                <label>[B]$INFO[Window.Property(user.name)][/B]</label>
            </control>

            <!-- User Menu Flyout (opens to right of expanded rail) -->
            <control type="group" id="901">
                <visible>Control.HasFocus(250) | !String.IsEmpty(Window.Property(show.options))</visible>
                <posx>368</posx>
                <posy>{{ vscale(-340) }}</posy>
                <control type="image" id="801">
                    <posx>-24</posx>
                    <posy>{{ vscale(-24) }}</posy>
                    <width>368</width>
                    <height>{{ vscale(146) }}</height>
                    <texture border="32">{{ theme.modern.assets.dialog_panel }}</texture>
                </control>
                <control type="list" id="250">
                    <hitrect x="0" y="-10" w="320" h="422" />
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>320</width>
                    <height>{{ vscale(422) }}</height>
                    <onleft>202</onleft>
                    <onright>202</onright>
                    <onunfocus>SetProperty(show.options,)</onunfocus>
                    <scrolltime>180</scrolltime>
                    <orientation>vertical</orientation>
                    <itemlayout height="{{ vscale(66) }}">
                        <control type="label">
                            <posx>22</posx>
                            <posy>0</posy>
                            <width>276</width>
                            <height>{{ vscale(66) }}</height>
                            <font>font12</font>
                            <align>left</align>
                            <aligny>center</aligny>
                            <textcolor>{{ theme.colors.text }}</textcolor>
                            <label>$INFO[ListItem.Label]</label>
                        </control>
                    </itemlayout>
                    <focusedlayout height="{{ vscale(66) }}">
                        <control type="image">
                            <posx>4</posx>
                            <posy>{{ vscale(4) }}</posy>
                            <width>312</width>
                            <height>{{ vscale(58) }}</height>
                            <texture border="24">{{ theme.modern.assets.sidebar_active }}</texture>
                        </control>
                        <control type="label">
                            <posx>22</posx>
                            <posy>0</posy>
                            <width>276</width>
                            <height>{{ vscale(66) }}</height>
                            <font>font12</font>
                            <align>left</align>
                            <aligny>center</aligny>
                            <textcolor>{{ theme.colors.sidebar_text_active }}</textcolor>
                            <label>[B]$INFO[ListItem.Label][/B]</label>
                        </control>
                    </focusedlayout>
                </control>
            </control>
        </control>
    </control>
</control>
{% endwith %}
