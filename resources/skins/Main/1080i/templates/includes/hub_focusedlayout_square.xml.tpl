{% if core.layout == "modern" %}
<!-- Modern Square focused layout (232x232) - uses hub_id variable -->
<focusedlayout width="268" condition="String.IsEqual(Window.Property(hub.display.{{ hub_id }}),square)">
    <control type="group">
        <posx>20</posx>
        <posy>{{ vscale(44) }}</posy>
        <control type="group">
            <animation effect="zoom" start="100" end="107" time="110" center="116,{{ vscale(116) }}" reversible="false">Focus</animation>
            <animation effect="zoom" start="107" end="100" time="110" center="116,{{ vscale(116) }}" reversible="false">UnFocus</animation>
            <posx>0</posx>
            <posy>0</posy>
            <control type="image">
                <visible>Control.HasFocus({{ hub_id }})</visible>
                <posx>-20</posx>
                <posy>{{ vscale(-20) }}</posy>
                <width>272</width>
                <height>{{ vscale(272) }}</height>
                <texture border="42">{{ theme.modern.assets.focus_frame }}</texture>
            </control>
            <control type="group">
                <posx>0</posx>
                <posy>0</posy>
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(is.end))</visible>
                    <control type="image">
                        <posx>0</posx>
                        <posy>0</posy>
                        <width>232</width>
                        <height>{{ vscale(232) }}</height>
                        <texture diffuse="{{ theme.modern.masks.square }}" colordiffuse="{{ theme.colors.surface }}">script.plex/white-square.png</texture>
                    </control>
                    <control type="image">
                        <visible>String.IsEmpty(ListItem.Property(is.updating))</visible>
                        <posx>88</posx>
                        <posy>{{ vscale(72) }}</posy>
                        <width>56</width>
                        <height>{{ vscale(88) }}</height>
                        <texture colordiffuse="{{ theme.colors.accent }}">script.plex/indicators/chevron-white.png</texture>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.updating))</visible>
                        <posx>60</posx>
                        <posy>{{ vscale(60) }}</posy>
                        <width>112</width>
                        <height>{{ vscale(112) }}</height>
                        <texture>script.plex/home/busy.gif</texture>
                    </control>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>232</width>
                    <height>{{ vscale(232) }}</height>
                    <texture diffuse="{{ theme.modern.masks.square }}">$INFO[ListItem.Property(thumb.fallback)]</texture>
                    <aspectratio>scale</aspectratio>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>232</width>
                    <height>{{ vscale(232) }}</height>
                    <texture diffuse="{{ theme.modern.masks.square }}" background="true">$INFO[ListItem.Thumb]</texture>
                    <aspectratio>scale</aspectratio>
                </control>
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(progress))</visible>
                    <posx>10</posx>
                    <posy>{{ vscale(216) }}</posy>
                    <control type="image">
                        <posx>0</posx>
                        <posy>0</posy>
                        <width>212</width>
                        <height>{{ vscale(8) }}</height>
                        <texture border="4">script.plex/white-square-rounded-4r.png</texture>
                        <colordiffuse>{{ theme.colors.progress_track }}</colordiffuse>
                    </control>
                    <control type="image">
                        <posx>0</posx>
                        <posy>1</posy>
                        <width>212</width>
                        <height>{{ vscale(6) }}</height>
                        <texture>$INFO[ListItem.Property(progress)]</texture>
                        <colordiffuse>{{ theme.colors.progress }}</colordiffuse>
                    </control>
                </control>
                <control type="label">
                    <scroll>Control.HasFocus({{ hub_id }})</scroll>
                    <posx>0</posx>
                    <posy>{{ vscale(242) }}</posy>
                    <width>232</width>
                    <height>{{ vscale(30) }}</height>
                    <font>font10</font>
                    <align>left</align>
                    <textcolor>{{ theme.colors.text }}</textcolor>
                    <label>[B]$INFO[ListItem.Label][/B]</label>
                </control>
                <control type="label">
                    <scroll>Control.HasFocus({{ hub_id }})</scroll>
                    <visible>!String.IsEmpty(Window.Property(hub.text2lines.{{ hub_id }}))</visible>
                    <posx>0</posx>
                    <posy>{{ vscale(268) }}</posy>
                    <width>232</width>
                    <height>{{ vscale(28) }}</height>
                    <font>font10</font>
                    <align>left</align>
                    <textcolor>{{ theme.colors.accent }}</textcolor>
                    <label>$INFO[ListItem.Label2]</label>
                </control>
            </control>
        </control>
    </control>
</focusedlayout>
{% else %}
<!-- Square focused layout (244x244) - uses hub_id variable -->
<focusedlayout width="287" condition="String.IsEqual(Window.Property(hub.display.{{ hub_id }}),square)">
    <control type="group">
        <posx>55</posx>
        <posy>{{ vscale(72) }}</posy>
        <control type="group">
            <animation effect="zoom" start="100" end="110" time="100" center="122,{{ vscale(122) }}" reversible="false">Focus</animation>
            <animation effect="zoom" start="110" end="100" time="100" center="122,{{ vscale(122) }}" reversible="false">UnFocus</animation>
            <posx>0</posx>
            <posy>0</posy>
            <control type="image">
                <visible>Control.HasFocus({{ hub_id }})</visible>
                <posx>-40</posx>
                <posy>{{ vscale(-40) }}</posy>
                <width>324</width>
                <height>{{ vscale(324) }}</height>
                <texture border="42">script.plex/drop-shadow.png</texture>
            </control>
            <control type="group">
                <posx>5</posx>
                <posy>5</posy>
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(is.end))</visible>
                    <control type="image">
                        <posx>0</posx>
                        <posy>0</posy>
                        <width>244</width>
                        <height>{{ vscale(244) }}</height>
                        <texture colordiffuse="FF404040">script.plex/white-square.png</texture>
                    </control>
                    <control type="image">
                        <visible>String.IsEmpty(ListItem.Property(is.updating))</visible>
                        <posx>91.5</posx>
                        <posy>{{ vscale(72) }}</posy>
                        <width>61</width>
                        <height>{{ vscale(100) }}</height>
                        <texture colordiffuse="40000000">script.plex/indicators/chevron-white.png</texture>
                    </control>
                    <control type="image">
                        <visible>!String.IsEmpty(ListItem.Property(is.updating))</visible>
                        <posx>58</posx>
                        <posy>{{ vscale(58) }}</posy>
                        <width>128</width>
                        <height>{{ vscale(128) }}</height>
                        <texture>script.plex/home/busy.gif</texture>
                    </control>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>244</width>
                    <height>{{ vscale(244) }}</height>
                    <texture>$INFO[ListItem.Property(thumb.fallback)]</texture>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>244</width>
                    <height>{{ vscale(244) }}</height>
                    <texture background="true">$INFO[ListItem.Thumb]</texture>
                    <aspectratio>scale</aspectratio>
                </control>
                <control type="group">
                    <visible>!String.IsEmpty(ListItem.Property(progress))</visible>
                    <posx>0</posx>
                    <posy>{{ vscale(234) }}</posy>
                    <control type="image">
                        <posx>0</posx>
                        <posy>0</posy>
                        <width>244</width>
                        <height>{{ vscale(10) }}</height>
                        <texture>script.plex/white-square.png</texture>
                        <colordiffuse>{{ theme.colors.progress_track }}</colordiffuse>
                    </control>
                    <control type="image">
                        <posx>0</posx>
                        <posy>1</posy>
                        <width>244</width>
                        <height>{{ vscale(8) }}</height>
                        <texture>$INFO[ListItem.Property(progress)]</texture>
                        <colordiffuse>{{ theme.colors.progress }}</colordiffuse>
                    </control>
                </control>
                <control type="label">
                    <scroll>Control.HasFocus({{ hub_id }})</scroll>
                    <posx>0</posx>
                    <posy>{{ vscale(254) }}</posy>
                    <width>244</width>
                    <height>{{ vscale(35) }}</height>
                    <font>font10</font>
                    <align>center</align>
                    <textcolor>{{ theme.colors.text }}</textcolor>
                    <label>$INFO[ListItem.Label]</label>
                </control>
                <control type="label">
                    <scroll>Control.HasFocus({{ hub_id }})</scroll>
                    <visible>!String.IsEmpty(Window.Property(hub.text2lines.{{ hub_id }}))</visible>
                    <posx>0</posx>
                    <posy>{{ vscale(281) }}</posy>
                    <width>244</width>
                    <height>{{ vscale(35) }}</height>
                    <font>font10</font>
                    <align>center</align>
                    <textcolor>{{ theme.colors.text_muted }}</textcolor>
                    <label>$INFO[ListItem.Label2]</label>
                </control>
            </control>
            <control type="image">
                <visible>Control.HasFocus({{ hub_id }})</visible>
                <posx>0</posx>
                <posy>0</posy>
                <width>254</width>
                <height>{{ vscale(254) }}</height>
                <texture border="10">script.plex/home/selected.png</texture>
            </control>
        </control>
    </control>
</focusedlayout>
{% endif %}
