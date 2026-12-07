# coding=utf-8
"""
Tests for Modern (Vertical) UI layout, 5 modern skins, Spotlight hero, Home Watchlist
injection, and SeekDialog OSD / Info Card / pause controls.
"""
from __future__ import absolute_import, unicode_literals

import copy
import os
import xml.etree.ElementTree as ET
from types import SimpleNamespace
from unittest.mock import patch

from kodienv import ENV

ENV.abort_requested = True

import xbmcgui  # noqa: E402
from lib.templating.context import TEMPLATE_CONTEXTS  # noqa: E402
from lib.templating.modern_skins import (  # noqa: E402
    OVERLAY_COVER_ART_SIZES,
    MODERN_THEME_KEYS,
    SEEK_GEOMETRY,
    get_seek_geometry,
)
from lib.windows import home, seekdialog  # noqa: E402

from .base import KodiTestCase, MEDIA_DIR, TEMPLATE_DIR, make_engine  # noqa: E402
from .test_templates import LEFTOVER_SYNTAX_RE, OWN_ASSET_RE, render_theme  # noqa: E402


class ModernTemplateTest(KodiTestCase):
    def test_all_templates_are_pure_ascii(self):
        """
        TemplateEngine.write compares xbmcvfs.Stat().st_size() (bytes) against
        len(str) (chars). Any non-ASCII character causes a hang/timeout on device.
        """
        non_ascii = []
        for root, _, files in os.walk(TEMPLATE_DIR):
            for fn in sorted(files):
                if not fn.endswith(".tpl"):
                    continue
                path = os.path.join(root, fn)
                with open(path, "rb") as fp:
                    text = fp.read().decode("utf-8")
                bad = [ch for ch in text if ord(ch) > 127]
                if bad:
                    non_ascii.append((os.path.relpath(path, TEMPLATE_DIR), len(bad)))
        self.assertEqual([], non_ascii, "Templates contain non-ASCII chars: %r" % (non_ascii,))

    def test_modern_and_classic_layouts_render_all_skins_and_assets_exist(self):
        themes_to_check = list(MODERN_THEME_KEYS) + ["modern", "classic"]
        missing_assets = set()

        for layout in ("modern", "classic"):
            for theme_name in themes_to_check:
                context = copy.deepcopy(TEMPLATE_CONTEXTS)
                context["core"]["layout"] = layout
                context["core"]["seek_geom"] = get_seek_geometry(layout, theme_name)
                engine = make_engine(self.mktemp(), context=context)
                rendered = render_theme(engine, theme_name)

                for name, xml in rendered.items():
                    with self.subTest(layout=layout, theme=theme_name, template=name):
                        root = ET.fromstring(xml)
                        self.assertEqual("window", root.tag)
                        self.assertIsNone(
                            LEFTOVER_SYNTAX_RE.search(xml),
                            "Unrendered ibis syntax in %s/%s/%s" % (layout, theme_name, name),
                        )
                        for asset in OWN_ASSET_RE.findall(xml):
                            if not os.path.exists(os.path.join(MEDIA_DIR, asset)):
                                missing_assets.add(asset)

        self.assertEqual([], sorted(missing_assets), "Missing media assets referenced by templates")

    def test_layout_toggle_switches_home_and_seek_osd_markup(self):
        # Modern (Vertical) mode
        modern_ctx = copy.deepcopy(TEMPLATE_CONTEXTS)
        modern_ctx["core"]["layout"] = "modern"
        modern_ctx["core"]["seek_geom"] = get_seek_geometry("modern", "solaris")
        modern_rendered = render_theme(make_engine(self.mktemp(), context=modern_ctx), "solaris")

        self.assertIn("spotlight.title", modern_rendered["home"])
        self.assertIn("script.plex/modern/solaris/sidebar-panel.png", modern_rendered["home"])
        self.assertIn("script.plex/modern/solaris/osd-panel.png", modern_rendered["seek_dialog"])
        self.assertIn('id="805"', modern_rendered["seek_dialog"])
        # Remaining-time chip sits above the poster/thumb in Modern overview screens
        self.assertIn("<posy>-44</posy>", modern_rendered["pre_play"])
        self.assertIn("<posy>-44</posy>", modern_rendered["episodes"])

        # OSD button grouplist 400 must have direct button children (no anonymous wrapper groups)
        # so Kodi grouplist Left/Right navigation never gets trapped on Stop or hidden buttons.
        seek_root = ET.fromstring(modern_rendered["seek_dialog"])
        gl_400 = next(
            el for el in seek_root.iter("control")
            if el.attrib.get("type") == "grouplist" and el.attrib.get("id") == "400"
        )
        direct_children = list(gl_400.findall("control"))
        direct_ids = [c.attrib.get("id") for c in direct_children]
        self.assertEqual(
            ["421", "402", "422", "403", "404", "424", "405", "426", "407", "408", "409", "419", "410", "430", "412", "413"],
            direct_ids,
        )
        for child in direct_children:
            if child.attrib.get("id") in ("421", "426"):
                self.assertEqual("group", child.attrib.get("type"))
            else:
                self.assertIn(child.attrib.get("type"), ("button", "togglebutton"))
        # Chapters hint indicator below OSD buttons
        self.assertIn("script.plex/indicators/arrow-down.png", modern_rendered["seek_dialog"])

        # Classic mode
        classic_ctx = copy.deepcopy(TEMPLATE_CONTEXTS)
        classic_ctx["core"]["layout"] = "classic"
        classic_ctx["core"]["seek_geom"] = get_seek_geometry("classic", "modern")
        classic_rendered = render_theme(make_engine(self.mktemp(), context=classic_ctx), "modern")

        self.assertNotIn("spotlight.title", classic_rendered["home"])
        self.assertNotIn("script.plex/modern/solaris/osd-panel.png", classic_rendered["seek_dialog"])
        self.assertIn('id="805"', classic_rendered["seek_dialog"])
        self.assertNotIn("<posy>-44</posy>", classic_rendered["pre_play"])
        self.assertNotIn("<posy>-44</posy>", classic_rendered["episodes"])

    def test_sidebar_search_top_and_overlay_cover_art_variants_render(self):
        for search_top in (True, False):
            ctx = copy.deepcopy(TEMPLATE_CONTEXTS)
            ctx["core"]["layout"] = "modern"
            ctx["core"]["sidebar_search_top"] = search_top
            rendered = render_theme(make_engine(self.mktemp(), context=ctx), "solaris")
            ET.fromstring(rendered["home"])

        for size_key, size_spec in OVERLAY_COVER_ART_SIZES.items():
            ctx = copy.deepcopy(TEMPLATE_CONTEXTS)
            ctx["core"]["layout"] = "modern"
            ctx["core"]["overlay_cover_art"] = dict(size_spec)
            rendered = render_theme(make_engine(self.mktemp(), context=ctx), "ambient-chroma")
            xml = rendered["seek_dialog"]
            ET.fromstring(xml)
            if size_key == "off":
                self.assertNotIn("coverart-r10.png", xml)
            else:
                self.assertIn("coverart-r10.png", xml)

    def test_no_new_grouplist_button_wrappers_or_dangling_nav_across_all_templates(self):
        """
        Regression guard across every rendered template:
        1. Modern layout must never introduce new <control type="group"> wrappers around
           focusable controls inside any <control type="grouplist"> (which traps Kodi
           grouplist D-pad navigation, as seen on OSD buttons and themed_button rows).
        2. Modern layout must never introduce dangling navigation target IDs.
        """
        focusable = {
            "button", "togglebutton", "radiobutton", "edit",
            "spincontrol", "spincontrolex", "slider", "sliderex",
            "list", "wraplist", "fixedlist", "panel",
        }
        nav_tags = ("onup", "ondown", "onleft", "onright")

        def render_all(layout, theme_name):
            ctx = copy.deepcopy(TEMPLATE_CONTEXTS)
            ctx["core"]["layout"] = layout
            ctx["core"]["seek_geom"] = get_seek_geometry(layout, theme_name)
            return render_theme(make_engine(self.mktemp(), context=ctx), theme_name)

        def scan(xml_str):
            root = ET.fromstring(xml_str)
            all_ids = {el.attrib["id"] for el in root.iter("control") if "id" in el.attrib}
            wrapped = set()
            for gl in root.iter("control"):
                if gl.attrib.get("type") != "grouplist":
                    continue
                gl_id = gl.attrib.get("id")
                for ch in gl.findall("control"):
                    if ch.attrib.get("type") == "group":
                        inner = tuple(
                            (c.attrib.get("type"), c.attrib.get("id"))
                            for c in ch.iter("control")
                            if c.attrib.get("type") in focusable
                        )
                        if inner:
                            wrapped.add((gl_id, ch.attrib.get("id"), inner))
            dangling = set()
            for dc in root.iter("defaultcontrol"):
                t = (dc.text or "").strip()
                if t.isdigit() and t not in all_ids:
                    dangling.add(("defaultcontrol", None, t))
            for el in root.iter("control"):
                cid = el.attrib.get("id")
                for tag in nav_tags:
                    for nav in el.findall(tag):
                        t = (nav.text or "").strip()
                        if t.isdigit() and t not in all_ids:
                            dangling.add((tag, cid, t))
            return wrapped, dangling

        classic = render_all("classic", "modern")
        modern = render_all("modern", "solaris")
        for name in sorted(modern):
            with self.subTest(template=name):
                c_wrap, c_dang = scan(classic[name])
                m_wrap, m_dang = scan(modern[name])
                self.assertEqual(set(), m_wrap - c_wrap, "New grouplist wrapper(s) in %s" % name)
                self.assertEqual(set(), m_dang - c_dang, "New dangling nav target(s) in %s" % name)


class FakeAction(int):
    """Kodi xbmcgui.Action behaves like an int with getId() and getButtonCode()."""

    def getId(self):
        return int(self)

    def getButtonCode(self):
        return 0


class StubSeekDialog(seekdialog.SeekDialog):
    """Minimal SeekDialog subclass exercising Modern OSD/Info/Pause logic."""

    def __init__(self, layout="modern", theme="solaris", show_osd_on_pause=True):
        p = SimpleNamespace(
            isExternal=False,
            playerObject=SimpleNamespace(startOffset=0),
            playState="playing",
            STATE_PLAYING="playing",
            STATE_PAUSED="paused",
            STATE_STOPPED="stopped",
            position=120.0,
            video=None,
            handler=None,
        )
        p.getTime = lambda: p.position
        self.handler = SimpleNamespace(
            player=p,
            seekOnStart=None,
            waitingForSOS=False,
            seekBackTo=None,
            seekBackToDone=True,
            pausedForSeek=False,
            playlist=None,
            creditMarkerHit=None,
        )
        self.props = {"initialized": "1"}
        self._closing = False
        self.initialized = True
        self._ignoreTick = False
        self._ignoreInput = False
        self._lastAction = None
        self.previousFocusID = None
        self._playerDebugActive = False
        self._playerNativePPIActive = False
        self.hasDialog = False
        self.playlistDialog = None
        self.playlistDialogVisible = False
        self._seeking = False
        self._applyingSeek = False
        self._seekingWithoutOSD = False
        self.waitingForBuffer = False
        self._abortBufferWait = False
        self._osdHideAnimationTimeout = 0
        self.timeout = 0
        self.autoSeekTimeout = None
        self.pausedAt = None
        self.idleTime = None
        self.stopPlaybackOnIdle = False
        self.resumeSeekBehind = False
        self.resumeSeekBehindPause = False
        self.resumeSeekBehindAfter = 0
        self.useAlternateSeek = False
        self.videoPausedForAudioStreamChange = False
        self.ldTimer = False
        self._currentMarker = None
        self._markers = []
        self.chapters = []
        self.offset = 120000
        self.selectedOffset = 120000
        self._duration = 3600000
        self.baseOffset = 0
        self.isDirectPlay = True
        self.isTranscoded = False
        self.no_spoilers = []
        self.showOsdOnPause = show_osd_on_pause
        self.uiLayout = layout
        self.uiTheme = theme
        self._applySeekGeometry()
        self.show_osd_calls = 0
        self.hide_osd_calls = 0
        self.stop_calls = 0

    def getFocusId(self):
        return 406

    def setProperty(self, name, value):
        self.props[name] = value

    def getProperty(self, name):
        return self.props.get(name, "")

    def getBoolProperty(self, name):
        return bool(self.getProperty(name))

    def osdVisible(self):
        return bool(self.props.get("show.OSD"))

    def showOSD(self, focusButton=True):
        self.show_osd_calls += 1
        self.hideInfoCard()
        self.setProperty("show.OSD", "1")

    def hideOSD(self, skipMarkerFocus=False, closing=False, delete=False):
        self.hide_osd_calls += 1
        self.setProperty("show.OSD", "")

    def stop(self):
        self.stop_calls += 1

    def sendTimeline(self, **kwargs):
        pass

    def resetTimeout(self):
        pass

    def _updateCoverArtAndInfoCard(self):
        self.setProperty("info.title", "Test Movie")


class ModernSeekDialogTest(KodiTestCase):
    def test_seek_geometry_profiles(self):
        self.assertEqual(SEEK_GEOMETRY["classic"], get_seek_geometry("classic", "solaris"))
        self.assertEqual(SEEK_GEOMETRY["modern_floating"], get_seek_geometry("modern", "solaris"))
        self.assertEqual(SEEK_GEOMETRY["modern_docked"], get_seek_geometry("modern", "cinema-noir"))

        d_float = StubSeekDialog(layout="modern", theme="solaris")
        self.assertEqual(96, d_float.BAR_X)
        self.assertEqual(1728, d_float.SEEK_IMAGE_WIDTH)

        d_dock = StubSeekDialog(layout="modern", theme="cinema-noir")
        self.assertEqual(64, d_dock.BAR_X)
        self.assertEqual(1792, d_dock.SEEK_IMAGE_WIDTH)

        d_classic = StubSeekDialog(layout="classic", theme="modern")
        self.assertEqual(0, d_classic.BAR_X)
        self.assertEqual(1920, d_classic.SEEK_IMAGE_WIDTH)

    def test_info_card_toggle_and_back_dismissal(self):
        d = StubSeekDialog()
        d.showOSD()
        self.assertTrue(d.osdVisible())

        info_action = getattr(xbmcgui, "ACTION_SHOW_INFO", 11)
        d.onAction(FakeAction(info_action))
        self.assertTrue(d.getBoolProperty("show.info_card"))
        self.assertFalse(d.osdVisible())

        # Back dismisses the Info Card without stopping playback
        d.onAction(FakeAction(xbmcgui.ACTION_NAV_BACK))
        self.assertFalse(d.getBoolProperty("show.info_card"))
        self.assertEqual(0, d.stop_calls)

    def test_pause_shows_osd_and_resume_hides_osd_and_info(self):
        d = StubSeekDialog(show_osd_on_pause=True)
        d.setProperty("show.info_card", "1")
        d.player.playState = d.player.STATE_PAUSED

        d.onPlayBackPaused()
        self.assertTrue(d.osdVisible())
        self.assertFalse(d.getBoolProperty("show.info_card"))

        # Resuming hides both OSD and Info Card
        d.player.playState = d.player.STATE_PLAYING
        d.onPlayBackResumed()
        self.assertFalse(d.osdVisible())
        self.assertFalse(d.getBoolProperty("show.info_card"))

    def test_idempotent_dedicated_pause_and_play_actions(self):
        d = StubSeekDialog(show_osd_on_pause=True)

        # Dedicated Pause when already paused raises OSD without delegating
        d.player.playState = d.player.STATE_PAUSED
        d.setProperty("show.OSD", "")
        with patch.object(seekdialog.kodigui.BaseDialog, "onAction") as base_action:
            d.onAction(FakeAction(xbmcgui.ACTION_PAUSE))
            self.assertTrue(d.osdVisible())
            base_action.assert_not_called()

        # Dedicated Play when already playing dismisses OSD & Info Card without pausing
        d.player.playState = d.player.STATE_PLAYING
        d.setProperty("show.OSD", "1")
        d.setProperty("show.info_card", "1")
        with patch.object(seekdialog.kodigui.BaseDialog, "onAction") as base_action:
            d.onAction(FakeAction(xbmcgui.ACTION_PLAYER_PLAY))
            self.assertFalse(d.osdVisible())
            self.assertFalse(d.getBoolProperty("show.info_card"))
            base_action.assert_not_called()

    def test_selecting_chapter_while_paused_resumes_playback_immediately(self):
        from unittest.mock import Mock
        from lib import player as pm4k_player

        # 1. SeekDialog passes resume_if_paused=True when selecting a chapter
        d = StubSeekDialog()
        d.showChapters = True
        d.lastFocusID = d.BIG_SEEK_LIST_ID
        d.bigSeekChanged = 600500
        d.setProperty("show.chapters", "1")
        d.updateBigSeek = Mock()
        d.updateProgress = Mock()
        d._performSeek = Mock()

        d.onFocus(d.MAIN_BUTTON_ID)
        d._performSeek.assert_called_once_with(offset=600500, resume_if_paused=True)
        self.assertEqual("", d.getProperty("show.chapters"))
        self.assertFalse(d.osdVisible())

        # 2. SeekPlayerHandler Direct Play (standard seekTime) calls control('play') when paused
        handler = pm4k_player.SeekPlayerHandler.__new__(pm4k_player.SeekPlayerHandler)
        handler._videoStartup = None
        handler.ended = False
        handler.mode = handler.MODE_ABSOLUTE
        handler.useAlternateSeek = False
        handler.seekBackTo = None
        handler.seekingBackTo = False
        handler.unPauseAfterSeek = False
        handler.blackout = False
        handler.player = Mock(
            isExternal=False,
            playState="paused",
            STATE_PAUSED="paused",
            STATE_PLAYING="playing",
            STATE_BUFFERING="buffering",
            pauseAfterPlaybackStarted=False,
            _videoStartup=None,
            _preparingVideoStartup=None,
        )
        handler.player.handler = handler
        handler.player.playerObject.offsetIsValid.return_value = True
        handler.player.getTotalTime.return_value = 3600.0

        handler.seek(600500, resume_if_paused=True)
        handler.player.seekTime.assert_called_once_with(600.5)
        handler.player.control.assert_called_once_with("play")

        # Regular seek (resume_if_paused=False) stays paused
        handler.player.seekTime.reset_mock()
        handler.player.control.reset_mock()
        handler.seek(600500, resume_if_paused=False)
        handler.player.seekTime.assert_called_once_with(600.5)
        handler.player.control.assert_not_called()

        # 3. Transcode / reload path does not re-pause when resume_if_paused=True
        handler.mode = handler.MODE_RELATIVE
        handler.player.pauseAfterPlaybackStarted = True
        handler.seek(600500, resume_if_paused=True)
        self.assertFalse(handler.player.pauseAfterPlaybackStarted)
        handler.player._playVideo.assert_called_once()

        handler.player._playVideo.reset_mock()
        handler.seek(600500, resume_if_paused=False)
        self.assertTrue(handler.player.pauseAfterPlaybackStarted)


class FakeHomeHub(object):
    def __init__(self, hub_identifier, title, htype="movie", items=None):
        self.hubIdentifier = hub_identifier
        self.title = title
        self.type = htype
        self.items = items if items is not None else [object()]

    def getCleanHubIdentifier(self, is_home=False):
        return self.hubIdentifier


class ModernHomeTest(KodiTestCase):
    def _make_home(self):
        win = home.HomeWindow.__new__(home.HomeWindow)
        win.props = {}
        win.setProperty = lambda k, v: win.props.__setitem__(k, v)
        win.setProperties = lambda keys, v: [win.props.__setitem__(k, v) for k in keys]
        win.isModernLayout = True
        win._spotlightSeq = 0
        win._spotlightKey = None
        win._spotlightTimer = None
        win._shuttingDown = False
        win.no_spoilers = []
        win.tasks = []
        win.sectionHubs = {}
        win.hubControls = [None] * 5
        win._lastHubFocusID = None
        win.focused_ids = []
        win.setFocusId = lambda cid: win.focused_ids.append(cid)
        win.checkHubItem = lambda cid: None
        win.focusFirstValidHub = lambda idx=0: win.focused_ids.append(("first", idx))
        return win

    def test_spotlight_populates_movie_and_hides_episode_spoilers(self):
        win = self._make_home()
        movie = SimpleNamespace(
            ratingKey="101",
            type="movie",
            title="Dune: Part Two",
            year=2024,
            duration=SimpleNamespace(asInt=lambda: 9960000),
            contentRating="PG-13",
            summary="Paul Atreides unites with the Fremen.",
            genres=lambda: [SimpleNamespace(tag="Sci-Fi"), SimpleNamespace(tag="Adventure")],
            rating="",
            audienceRating="",
            clearLogo="",
        )
        with patch.object(home.backgroundthread.BGThreader, "addTask"):
            win.updateSpotlightFrom(movie, immediate=True)

        self.assertEqual("Dune: Part Two", win.props["spotlight.title"])
        self.assertEqual("PG-13", win.props["spotlight.content_rating"])
        self.assertIn("2024", win.props["spotlight.meta"])
        self.assertIn("Sci-Fi", win.props["spotlight.meta"])
        self.assertIn("Paul Atreides", win.props["spotlight.summary"])

        # Episode spoiler hiding when unwatched
        win.no_spoilers = ["unwatched", "hide_summary"]
        ep = SimpleNamespace(
            ratingKey="202",
            type="episode",
            grandparentTitle="Severance",
            title="Hello, Ms. Cobel",
            parentIndex="2",
            index="1",
            isWatched=False,
            year=2025,
            duration=SimpleNamespace(asInt=lambda: 3000000),
            contentRating="TV-MA",
            summary="Secret plot twist spoiler.",
            clearLogo="",
        )
        with patch.object(home.backgroundthread.BGThreader, "addTask"):
            win.updateSpotlightFrom(ep, immediate=True)

        self.assertEqual("Severance", win.props["spotlight.title"])
        self.assertEqual("", win.props["spotlight.summary"])

    def test_watchlist_hub_injected_after_video_hubs_and_before_music(self):
        win = self._make_home()
        home_sec = SimpleNamespace(key=None, title="Home")
        movies_sec = SimpleNamespace(key="1", title="Movies")
        wl_sec = SimpleNamespace(key="watchlist", title="Watchlist")

        # Even if Discover's sectionHubs contains watchlist.continueWatching,
        # Home must NEVER inject it (would create a duplicate Continue Watching row).
        discover_cw = FakeHomeHub("watchlist.continueWatching", "Continue Watching", htype="mixed")
        win.sectionHubs[wl_sec.key] = [discover_cw]
        win._homeWatchlistHub = None

        video1 = FakeHomeHub("home.continue", "Continue Watching", htype="mixed")
        video2 = FakeHomeHub("home.movies.recent", "Recently Added Movies", htype="movie")
        music1 = FakeHomeHub("home.music.recent", "Recently Added Music", htype="album")

        with patch.object(home, "watchlist_section", wl_sec), \
             patch.object(home.util, "getUserSetting", return_value=True):
            without_wl = win._injectHomeWatchlistHub([video1, video2, music1], home_sec)
            self.assertEqual(
                ["home.continue", "home.movies.recent", "home.music.recent"],
                [h.hubIdentifier for h in without_wl],
            )

            wl_hub = FakeHomeHub("watchlist.all", "Watchlist", htype="mixed")
            win._homeWatchlistHub = wl_hub
            result = win._injectHomeWatchlistHub([video1, video2, music1], home_sec)
            self.assertEqual(
                ["home.continue", "home.movies.recent", "watchlist.all", "home.music.recent"],
                [h.hubIdentifier for h in result],
            )
            # Non-home sections are untouched
            sec_result = win._injectHomeWatchlistHub([video2], movies_sec)
            self.assertEqual(["home.movies.recent"], [h.hubIdentifier for h in sec_result])

        # Respects disabled toggle
        with patch.object(home, "watchlist_section", wl_sec), \
             patch.object(home.util, "getUserSetting", return_value=False):
            disabled_result = win._injectHomeWatchlistHub([video1, music1], home_sec)
            self.assertEqual(["home.continue", "home.music.recent"], [h.hubIdentifier for h in disabled_result])

    def test_continue_watching_posters_setting_all_modes(self):
        ep_hub = FakeHomeHub("home.continue", "Continue Watching", htype="episode")
        cw_hub = FakeHomeHub("continueWatching", "Continue Watching", htype="mixed")

        cases = [
            # (layout_is_modern, setting_value, hub, expected_display, expected_ar16x9)
            (True, "auto", ep_hub, "poster", False),
            (True, "auto", cw_hub, "poster", False),
            (False, "auto", ep_hub, "ar16x9", True),
            (False, "auto", cw_hub, "poster", False),
            (True, "on", ep_hub, "poster", False),
            (False, "on", ep_hub, "poster", False),
            (True, "off", ep_hub, "ar16x9", True),
            (True, "off", cw_hub, "ar16x9", True),
            (False, "off", cw_hub, "ar16x9", True),
        ]
        for is_modern, pref, hub_obj, expected_display, expected_16x9 in cases:
            with self.subTest(is_modern=is_modern, pref=pref, hub=hub_obj.hubIdentifier):
                win = self._make_home()
                win.isModernLayout = is_modern
                with patch.object(home.util, "getSetting", return_value=pref):
                    self.assertEqual(expected_display, win.getHubDisplayType(hub_obj, hub_obj.hubIdentifier))
                    flags = win.getHubRenderFlags(hub_obj, hub_obj.hubIdentifier)
                    self.assertEqual(expected_16x9, flags["ar16x9"])
                    self.assertEqual(expected_16x9, flags["with_art"])
                    self.assertTrue(flags["with_progress"])

        # Watchlist All hub uses posters and hides progress
        win = self._make_home()
        wl_hub = FakeHomeHub("watchlist.all", "Watchlist", htype="mixed")
        self.assertEqual("poster", win.getHubDisplayType(wl_hub, "watchlist.all"))
        wl_flags = win.getHubRenderFlags(wl_hub, "watchlist.all")
        self.assertFalse(wl_flags["ar16x9"])
        self.assertFalse(wl_flags["with_progress"])

    def test_focus_frame_and_sidebar_pill_asset_geometry(self):
        from PIL import Image

        for skin in MODERN_THEME_KEYS:
            with self.subTest(skin=skin):
                # Focus frame solid border must sit OUTSIDE pad=20 (e.g. x=17, y=100)
                # so it is never hidden behind poster artwork placed at (-20, -20, +40, +40).
                ff_path = os.path.join(MEDIA_DIR, "script.plex", "modern", skin, "focus-frame.png")
                with Image.open(ff_path) as ff:
                    self.assertEqual((200, 200), ff.size)
                    _, _, _, border_alpha = ff.getpixel((17, 100))
                    self.assertGreaterEqual(border_alpha, 240, "%s focus-frame border too dim at x=17" % skin)
                    _, _, _, interior_alpha = ff.getpixel((100, 100))
                    self.assertEqual(0, interior_alpha)

                # Sidebar active pill uses pad=6 and r<=18 -> solid across icon region
                sb_path = os.path.join(MEDIA_DIR, "script.plex", "modern", skin, "sidebar-active.png")
                with Image.open(sb_path) as sb:
                    self.assertEqual((160, 72), sb.size)
                    _, _, _, center_alpha = sb.getpixel((80, 36))
                    self.assertGreater(center_alpha, 40)

    def test_modern_clicking_home_in_sidebar_enters_hubs(self):
        win = self._make_home()
        win.hubControls[0] = object()
        home_item = SimpleNamespace(dataSource=SimpleNamespace(type="home", key=None))
        win.sectionList = SimpleNamespace(getSelectedItem=lambda: home_item)
        win.sectionClicked()
        self.assertEqual([("first", 0)], win.focused_ids)

    def test_new_continue_watching_defaults_on_for_modern_skins(self):
        from lib import util as pm4k_util
        from lib.windows import settings as pm4k_settings
        from .base import ensure_plex_interface

        iface = ensure_plex_interface()
        cw_setting = next(
            s for s in pm4k_settings.Settings.SETTINGS["ui"][1]
            if getattr(s, "ID", None) == "hubs_use_new_continue_watching"
        )

        # Unset defaults: Modern layout (default) -> True
        ENV.settings.clear()
        self.assertTrue(pm4k_util.defaultNewContinueWatching())
        self.assertTrue(pm4k_util.getSetting("hubs_use_new_continue_watching"))
        self.assertTrue(iface.getPreference("hubs_use_new_continue_watching"))
        self.assertTrue(cw_setting.get())

        # Classic layout + non-modern theme -> False
        ENV.settings["ui_layout"] = "classic"
        ENV.settings["theme"] = "modern"
        self.assertFalse(pm4k_util.defaultNewContinueWatching())
        self.assertFalse(pm4k_util.getSetting("hubs_use_new_continue_watching"))
        self.assertFalse(iface.getPreference("hubs_use_new_continue_watching"))
        self.assertFalse(cw_setting.get())

        # Classic layout + Modern skin -> True
        ENV.settings["theme"] = "ambient-chroma"
        self.assertTrue(pm4k_util.defaultNewContinueWatching())
        self.assertTrue(iface.getPreference("hubs_use_new_continue_watching"))
        self.assertTrue(cw_setting.get())

        # Explicit user overrides are always respected
        ENV.settings["ui_layout"] = "modern"
        ENV.settings["theme"] = "solaris"
        ENV.settings["hubs_use_new_continue_watching"] = "false"
        self.assertFalse(iface.getPreference("hubs_use_new_continue_watching"))
        self.assertFalse(cw_setting.get())

        ENV.settings["ui_layout"] = "classic"
        ENV.settings["theme"] = "classic"
        ENV.settings["hubs_use_new_continue_watching"] = "true"
        self.assertTrue(iface.getPreference("hubs_use_new_continue_watching"))
        self.assertTrue(cw_setting.get())

    def test_focus_active_hub_restores_last_or_falls_back(self):
        win = self._make_home()
        win.hubControls[2] = object()
        win._lastHubFocusID = 402
        win.focusActiveHub()
        self.assertEqual([402], win.focused_ids)

        win._lastHubFocusID = 404  # empty slot
        win.focusActiveHub()
        self.assertEqual([402, ("first", 0)], win.focused_ids)

    def test_fork_updater_configuration_and_versioning(self):
        from lib.updater import ForkUpdater, get_updater
        from lib.version import version_compare

        self.assertIs(ForkUpdater, get_updater("fork"))
        upd = get_updater("fork")(branch="develop_kodi21")
        self.assertEqual("C-i-X-e-l/plex-for-kodi", upd.repo)
        self.assertEqual("feat/modern-vertical-ui", upd.branch)
        self.assertEqual(
            "https://raw.githubusercontent.com/C-i-X-e-l/plex-for-kodi/feat/modern-vertical-ui/addon.xml",
            upd.info_url,
        )
        self.assertEqual(
            "https://github.com/C-i-X-e-l/plex-for-kodi/archive/refs/heads/feat/modern-vertical-ui.zip",
            upd.download_url,
        )
        self.assertIsNone(upd.get_ref())

        # Debian/Kodi version ordering for fork releases and upstream merges
        self.assertGreater(version_compare("1.17.13+modern.1", "1.17.13"), 0)
        self.assertGreater(version_compare("1.17.13+modern.2", "1.17.13+modern.1"), 0)
        self.assertGreater(version_compare("1.17.14+modern.1", "1.17.13+modern.99"), 0)
        self.assertGreater(version_compare("1.17.13+modern.1", "1.3.19"), 0)

