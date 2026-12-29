# Versions

## 0.13.0: Godot 4.8

### Changes

* Updated to Godot 4.8
* Moved render (|-53) resize bar from with the buttons to the right side
* Changed how |-53 scales to use a more built-in feature. As a side-effect, scaling the visual causes 'shimmering' because the resolution scales until an integer can split it.
* Halved time it takes for tooltips to appear

### Fixes

* Updated systems to new DSCR changes. Numbers are now digit-by-digit, like in the game! Woo! Also, maximum signals have increased from 2000 to 3000.
	* Numbers greater than 9 can still be sent by pipe-escaping
	* `095` will send as `0, 9, 5`, which is three signals
	* `|095` will send as `95` (9 * 10 + 5), which is one signal
* Fixed poor performance of Library ([Phizilion](https://github.com/A5TR0spud/dscr_asterclient/commits?author=Phizilion))
* Disable sorting autocomplete options by size, to allow fuzzy search to sort by its own metric. (Sugar)
* Fixed image fresnel psuedo-shading in orthographic view pointing at the camera instead of in the direction opposite the camera's direction

## 0.12.0: Library 2.0

### ⚠️ ¡! |-230 |-145 ¡! WARNING ¡! UWAGA ¡! AVERTISSEMENT ¡! ОСТОРОЖНО ¡! ⚠️

Loading this version will change the data structure of library data.
It will save the old file as `old_library_data.json` in the same save directory.
This means that downgrading is more difficult.
Downgrading will not delete any data from the new library unless you overwrite `root` or `version`.

### Additions

* Library now allows creation of folders
* Added Pусский/Russian translations by Konstans (@konstans_ on Discord)! Hell yeah! (With some supplemental additions by Mii)
* Added copy button to renders/images/visuals (|-53)
* Added projection toggle to renders/images/visuals (|-53): perspective vs orthographic
* Can now use `ctrl`/`cmd`+`enter` for newline (in addition to existing `shift`+`enter`)
* New setting: callsign jingle. Matches the tone of Relay3544

### Changes

* Changed library data format to allow directories
* Library:
	* Type into search bar and press the left button to create a folder
	* Type into search bar and press the right button to create a transmission
	* Click either with an empty search bar to change where the currently loaded transmission will be saved
	* Right click an item to bring up a menu:
		* Folders: rename, empty folder, move into folder, delete
		* Transmissions: rename, move into folder, delete
	* Emptying a folder moves all of its contents into the parent folder
	* Deleting cannot be undone!
	* Emptying and deleting require a confirmation
	* Pressing move into folder and then the back button will move it into its parent
	* Delete button is now disabled if it wouldn't do anything
* Unread tabs now get a blue underline. Pinged tabs now get a red underline.

### Fixes

* Notifications play again when tabbed out of chat (such as in the Library)
* Fixed hiding and showing a tab without rearranging it in one session causing it to lose its position when next booting up
* Fixed inserting a transmission showing the autocomplete menu
* Potentially fixed issue causing callsigns in online tab to be out of order
* Fixed CHAT_CHANNEL_PINGED appearing as channel/tab name when pinged

## 0.11.1

### Fixes

* Fixed |-326

## 0.11.0: 🇫🇷

### Additions

* Added Français/French translations by Mii (@itsmii_ on Discord)! Hell yeah!
* Multiple renders (|-53) can be in each transmission

### Changes

* Moved attention requesting to new setting (Sugar)
* Searching dictionary by names now orders by likeness instead of frequency
* Signal tooltips now show the first x characters of your notes. This is based on the truncation setting.
* Dictionary is now in DSCR mode by default
  * Signals will no longer be parsed if they are undefined
* All volume labels are now clickable
* Reduced Excessive Use of Title-case in English UI

### Fixes

* Taskbar now shows normal instead of 0% when connected (Sugar)
* Aligned center of rendered grid lines rather than edges to a grid size of 8x8 (Sugar)
* Fixed double-quotes (") breaking tooltips thus spamming text that should be invisible

## 0.10.7.2

### Additions

* Being pinged now has a unique unread marker
* Added |-577 support for the following: |-807, |-157403, |-157457, |-157458, |-157459
  * And basic/ugly support for: |-310, |-311, |-312
* Getting a ping with pings muted or a new message with system muted now "requests attention" to the OS. On Windows, this flashes the taskbar icon.
* Taskbar should show when its connecting

## 0.10.7.1

### Fixes

* Fixed |-326 being shared across multiple transmissions

## 0.10.7

### Additions

* Added support for colors 65-128
* Added support for |-326

### Changes

* Low contrast now defaults to on

## 0.10.6.2

### Additions

* Added hotkey for quick transmission menu: `ctrl`+`t`
* Added low contrast setting

## 0.10.6.1

### Changes

* Got more specific with the m0 translation of the m0 particle reference table

### Fixes

* Fixed incorrect Hydrogen color in m0 particle reference table (32 -> 61)

## 0.10.6

### Additions

* Added formatting option for numbers
* Added alternative layout for periodic table (Sugar)
* Added reference for size and color of m0 atomic structures
* Added cm and and Octoid-sun mass to Reference tab (Sugar)
* Added setting for pipe-escaping. Disabling it is more akin to Relay3544
* Added keybind for toggling m0 UI directly: `ctrl`+`0`
  * (`ctrl` can be substituted for `cmd` for self-building mac users (Sugar))
* Added keybinds for scaling UI size directly: `ctrl`+`-` and `ctrl`+`=`
* Added keybinds for swapping between meta-tabs: `f1`, `f2`, `f3`, `f4`
  * (`cmd`+number (Sugar))
* Added keybinds for swapping between sidebar tabs: `f5`, `f6`, `f7` (Sugar)

### Changes

* Overhauled parse-preview bar and it's now a setting
* Font size is now under interface settings instead of signal settings
* Reordered length units in Reference tab
* Updated Polski/Polish (Sugar)

### Fixes

* Fixed description edit never expanding and not scrolling down for new text
* Fixed unknown signal formatting not setting strikethrough
* Fixed loading saved Library transmissions changing the order on the right

## 0.10.5

### Additions

* Added setting to reduce resolution of visuals
* Added quick-Library-transmission-insert button next to chat input
* Your callsign being received in chat now plays a unique sound if a notification is applicable
* Added parse preview bar. Can hover over signals for frequencies.
* Added numerical base conversion to Reference
  * It supports bases 2, 3, 4, 7, 8, 10, 12, 16, two custom bases 2-32, and fractional components
  * Numbers can go up to roughly 2^60, more or less per base
* Hovering over numbers will attempt to translate them in the hint

### Changes

* Restructured Settings menu
* English:
  * Swapped some references to numbers as "signals" for "frequencies"
  * Swapped "Meteorite 0" for "Meteorite Message 0" in Reference
* M0:
  * Corrected sidebar-handedness and auto-number-delimiting settings not having proper syntax

### Fixes

* Signal counter in library now updates when language is changed

## 0.10.4

### Fixes

* Potentially fixed issue where invalid history data on disk would prevent history from existing at all

## 0.10.3

### Fixes

* Potentially fixed issue where failure to load history would brick the client's ability to receive messages

## 0.10.2

### Changes

* Translated Reference tab to Polski/Polish (Sugar)
* Unit conversion now uses singular/plural forms dynamically (Sugar)
* Periodic table now has a toggle for its language
* Removed element name preview from language menu

### Fixes

* Fixed element 8 being labelled as carbon (Sugar)

## 0.10.1

### Changes

* By popular demand, the periodic table now uses m0 translations
  * The language menu still has the UI toggle for easy switching

### Fixes

* Unit conversion for |-72 is fixed
* Half life of He-6 is now more accurately 0.80692 seconds rather than a compromise with the game's listed 0.8066 for a 0.8067
  * The game actually uses this number for conversion with |-72
* Fixed certain strings being forced to non-m0 after 0.10.0
* Fixed some bugs related to saving a word after untyping its signal

## 0.10.0: Making Science

### Additions

* Added Reference tab
* Split |-54 colorizer into its own setting. It can be disabled, work inline (only available with styling), or create a reference spectrum at the bottom
* Nicknames will translate piped signals (|). Pipes can be escaped by doubling them (ie. type '||-245' to get '|-245' instead of \<signal_-245\>)
* Can now click callsigns in chat to quickly start editing nickname
* Hovering over signals in transmissions now shows their signal numbers
* Added rename button to Library
* New setting: right-vs-left-handed sidebar. Defaults to right
* Can now move signal numbers

### Changes

* Due to the names of elements on the periodic table being useless or impossible to translate to Meteorese, Meteorese has been separated from the main language options into a UI preference
* Adjusted some translations/localizations
* Identicons dim in chat when the user is offline
* Sending a message scrolls to bottom
* Pressing Ctrl+E now sends
* Library submit button now changes based on whether it will overwrite or not
* System messages now support signal styling
* Middle clicking a channel tab now closes it
* Reduced tick rate from 25hz to 10hz
* Capped FPS to 60 and enabled low processor mode

### Fixes

* Saving transmissions in the Library now properly saves the JSON as an array of integers instead of appending ".0" to every number
* Disabled context menu in nickname edit
* Dictionary edit menu no longer closes on scrolling chat
* (?) Probably fixed history of channels being infiltrated by other channels
* Fixed rollover of history being inaccessible
* Pressing the make a signal button no longer adds it to the dictionary without updating the dictionary
* Holding up/down now continues to scroll autocomplete

## 0.9.0: Historical Record

### Additions

* Added message history!

### Changes

* Autocomplete order is now sorted shortest to longest and ensures currently selected is visible (Sugar)
* Can now right-click drag in images to pan the camera relative to its POV

### Fixes

* Fixed Setting: Do Dictionary Whitespace both not working and causing total collapse of the Main Channel if it's not first 
* Fixed auto-capitalization not working on accented letters (Sugar)
* Fixed select-all/undo/redo on Linux
* In images, -15 is now optional if at the end of the transmission
* Swapped out reconnection for the less convenient but not disastrous approach of *not* reconnecting and instead connecting anew. This fixes reconnection purgatory and will send the 10 most recent messages again but temporarily eats your original callsign.

## 0.8.6

### Additions

* Images now support -157442

### Changes

* Autocomplete menu no longer appears from navigating the caret/cursor

### Fixes

* Ctrl/alt+click works in library now
* Can no longer ctrl/alt+click numbers
* -702 no longer appears when outside a chat tab
* Reconnecting no longer bricks until callsign is changed

## 0.8.5

### Changes

* The key indicator in the skeleton key channel can now be clicked
* Rearranging channel tabs now saves the new order
* -702 now delimits at -30 as well

### Fixes

* Rearranging main chat no longer bricks it
* -577 now ceases in the Library when switching to a transmission that doesn't have one
* Switching to the Library no longer reloads the current transmission (-577 won't be so shy)
* (?) Potentially fixed potential issue that on unknown conditions could cause callsign to randomize a crap ton

## 0.8.4

### Additions

* Added UI Scale setting

### Changes

* Sending messages in the skeleton key channel now bypasses the auto-key system, so by default, they send to main chat
* Adjusted base resolution so that stretch mode is less bad by default
* Reading all channels now marks the skeleton key as read and vice versa
* Keys in the skeleton channel are now yellow to match vanilla DSCR

## 0.8.3

### Additions

* Added Polski / Polish translation! ([Sugar @trzyipol](https://github.com/A5TR0spud/dscr_asterclient/commits?author=Trzyipolkostkicukru))
* Added backup callsign and backup backup mode settings (can choose random vs increment)
* Added UI stretch setting

### Changes

* Everything is louder now, as the overall volume seemed to be too low
  * Volume slider now goes up to 2x rather than 1.5x
* Default volume label is now a button
* Tuned -577
* Fleshed out the -702 into an entire parser and added an exception to -100 (sometimes), -111, and -99
* Updated UI icons
* The skeleton key now works as expected

### Fixes

* Fixed the auto-number-separation setting not being translated from its key
* Adjusted how button-copying works so that the auto-number-separation setting doesn't screw with pasting leading zeroes when copying from Library
* Saving a transmission via Library and then pressing cancel now reverts to the save state instead of last loaded transmission
* Fixed the order of saved transmissions in the Library breaking
* (?) Fixed reconnecting never reintroducing yourself, causing a softlock

## 0.8.2

### Additions

* Added control panel for -577
* Added -122 and -11 support for -577, using the same logic/syntax as Relay3544
* Added setting to automatically insert -2 between numbers that have gaps between them before sending

### Changes

* Slightly thinned image visualization grid lines
* DSVE button now disappears when irrelevant
* Added another link button not unlike DSVE

## 0.8.1

### Fixes

* Text-to-signal conversion no longer skips a beat if a word contains a smaller word

## 0.8.0: Unvisual Object

### Additions

* Added basic support for -577 (Eearslya)
  * This doesn't include the wild syntax with -11 and such

### Changes

* Image recenter button now greys out when it wouldn't do anything
* Full list of updated ???? rules:
  * If the transmission starts with "???? |-2 |-2" then it will appear
  * If the transmission ends with "|-2 |-2 ????" then it will appear
  * If the transmission signal count is 3 or less and it contains a "????" not followed by "|-29" then it will appear
  * The dictionary must be set to DSCR in the sources tab
  * ???? must be defined in the dictionary
  * It must be enabled in settings (defaults to on and only visible when relevant)
* Dictionary sources now reload when the window gains focus
* Pressing enter in the Library now newlines instead of doing nothing
* "@-_UNDEF" formatting for unknown signals now defaults to off to help newcomers figure out how to type unknown signals
* Sped up sidebar dictionary system. Deleting, renaming, adding signals is much faster.
* Changing theme color now goes thing-by-thing instead of freezing all at once

### Fixes

* Fixed image resolution not changing with size when toggling the resolution button and then changing image size
* Clicking away from autocomplete options once again hides them
* Fixed the scrollbar in the dictionary menu causing a big empty space to appear when editing default formatting
* Disabled auto-translate so that setting a dictionary entry to a localization key by coincidence no longer hijacks what it says
* (?) Fixed dubious dictionary support selection
* Several text-to-signal conversion edge cases have been fixed
  * The new system should be case-insensitive and allow special characters on every letter past the first
  * Naming signals still forces caps and prevents special characters

## 0.7.5

### Additions

* Added button to send received transmission directly to library

### Changes

* (Subjectively) improved a certain visual effect
* Starting a message with "(the secret trigger word) |-2 |-2" now counts regardless of the length of the rest of the transmission
* The happy sound no longer plays when the window is unfocused

### Fixes

* A certain effect will no longer trigger seemingly spontaneously via other people triggering it in unviewed channels
* Dictionary edit popup's notes section now has a scrollbar for the purpose of handling long entries

## 0.7.4

### Additions

* Images can now be resized
  * Added a toggle per-image to scale resolution vs keep it chunky
  * Added button to images to reset camera position
* Added a happy fun sound for a particularly happy fun thing

### Changes

* DSVE button switched to icon button and moved rightward
* Button icons properly filter now (removes pixel artefacts on non-pixel icons)

### Fixes

* Adjusted the m0 localization for default image visibility setting to remove implication it enables/disables images entirely

## 0.7.3

### Additions

* Added search bar to library
* Added a special surprise! See changes for a hint at how to enable it

### Changes

* Added collapse button to library sidebar
* Dictionary search bar now uses fuzzy search (can accomodate some typos)
* Patched image renderer. It's faster now.
* The default channel and the unread marker are now localized
* Feature support levels can now be set per-dictionary in the Sources tab.
  * Default dictionary support level is meteorite 0
  * If the dictionary supports DSCR, images can use cubes
  * If using a non-meteor dictionary, irrelevant settings (image settings) are hidden
* Odd numbered callsigns now use a different, simpler, less duplicable identicon generation method (to reduce the chances of duplicates duplicates)
* Added custom underline/strikethrough implementation so they're not so hard to see
* Hovering over transmissions unhides the button styling on the transmission number, so that it being a button isn't so concealed

### Fixes

* Saving a new transmission to the library now sorts the same as on startup
* Overly long transmissions with no spaces no longer clip out of bounds
* Renaming the currently active dictionary should update where saved changes go
* Fixed cursor-wrapping in image rotation sometimes flipping pitch

## 0.7.2

### Changes

* Added signal counter to dictionary

### Fixes

* Fixed misaligned dictionaries having potentially incorrect colors when typed into the transmission editor (Eearslya)
* Fixed un-description-ed signals not appearing in the dictionary sidebar tab
* Clicking submit on a library entry before it registers now forces it to register before saving

## 0.7.1: Oh crap, that's like, the most important feature

### Fixes

* Button to create new signals works again

## 0.7.0: QoL Ad Infinitum

### Additions

* Added formatting option to remove spaces (Eearslya)
* Signals now color in the transmission editor(s). Undefined signals are red. (Eearslya)
* Callsigns tab now has a section at the bottom for named users even if they're offline
* Dictionary files can be loaded by dragging them onto the client. (Eearslya)
* Added localization. On opening for the first time, a prompt will block spoilers and ask for desired language.
  * This can be changed at any time by the button near the top right
  * Currently, the [localization csv](/Localization/lang.csv) only has Mete0rese and English translations
* New sources tab allows:
  * Saving/loading/editing a list of websockets and connecting to one
  * Saving/loading/duplicating/editing dictionary files and setting one as active
  * Replaced "open directory button" in Settings with "change directory button" in Sources that should handle nigh everything on its own
	* Valid files that already exist at the new location will not be overwritten

### Changes

* Old messages now unload if scrolled to the bottom
  * Scrolling up will reload them
* Notification sound now plays if you're in the tab and not scrolled down
* Page up and page down now scroll chat by 80% of the page height instead of not at all
* If someone leaves while you are editing their nickname, it will now wait before disappearing
* Moved todo out of in-program
* Callsign tab entries are more compact

### Fixes

* Clicking an autocomplete option works again
* Fixed holding certain keys not working if using autocomplete
* Fixed the copy buttons in the library being mislabeled and/or reversed

## 0.6.0: The Library

### Additions

* Added the transmission library tab
  * You can edit, preview, save, load, and copy transmissions
* New formatting option: indent/dedent
* New signal display options added to match Relay3544: bold, italic, strikethrough, background
* Numbers will be colored if preceded by |-54

### Changes

* Editing an entry you don't have defined now auto-selects the name
* Signal colors now save and load as hex for compatibility with Relay3544
* Signal colors now have hue, saturation, and value available
* Theme colors are less washed out
* Changed font
* Removed button click noises
* Reaching the signal cap now displays how many signals are in the message, up to 4096
* Now "reserves" callsign, that is, if your callsign is taken and the taker leaves, you will automatically get your callsign back

### Fixes

* Fixed leaving the skeleton key channel hiding main chat

## 0.5.1

### Changes

* Removed unknown signal buttons

### Fixes

* Fixed pressing CTRL deselecting received transmissions when hovering over them

## 0.5.0: QoL Again

### Additions

* Added a button in settings to open the save directory
  * If the OS allows it, it will also select a directory.txt file
	* This file can be edited to change where the program will look for the following:
	  * DICTIONARY-1.save
	  * nicknames.json
	  * settings.json
	* The files must be manually moved to the new directory
	* For anything to change, the client must be re-launched
* Added buttons to quickly define an unknown frequency when it's used in a transmission
* Added setting to disable "@_UNDEF" (instead using pipes (|))
* Added a setting to enable the following (Eearslya)
  * Signals can now be colored! (Eearslya)
  * Signals can now be underlined
* Ctrl or alt-clicking a signal now opens its dictionary edit menu (Eearslya)
  * This only applies to received transmissions

### Changes

* Deleting dictionary entries now prompts confirmation. Courtesy of [Eearslya](https://github.com/A5TR0spud/dscr_asterclient/commits?author=Eearslya) on Discord. Hell yeah
* Pressing the create dictionary entry button no longer clears the input fields
* Reverted autocomplete to the 0.4.1 system, with symbol escaping. This is the best of both worlds! (NikZapp)
* Adjusted image parsing to be more robust:
  * Now supports leading zeroes/separated digits (0.0 0 42 -> 0.0042 as opposed to 0.42 or an error)
  * The |-3 seperator between each |-52 is now optional
  * The very first |-52 signal is now optional
* Starting a number with 0 no longer eats it
	* Sending a positive number prefixed with a pipe still parses it (|05 -> 5)

### Fixes

* Reloading settings no longer deselects the current channel
* Sent numbers are capped to 18 digits long to avoid the signed 64-bit integer limit
  * Going beyond this will send the full number, they will just be invisibly "separated" every 18 digits
  * This causes artifacts in other numerical bases, unfortunately

## 0.4.2

### Changes

* Swapped autocomplete for a custom implementation that doesn't betray symbols such as "-"
  * As a result, the order, quantity, and quality of results has changed
* Adjusted channel open/close and discard sound to be more distinct from the redundant sound
* Reimplemented online user sorting

### Fixes

* Fixed the join channel command playing the "redundant" sound if the channel is already shown temporarily via /key or /join skeleton_key
* Fixed being able to paste in disallowed characters to filtered line edits (dictionary edit, search signal & word)
* Fixed "break on double" true/false not refreshing

## 0.4.1

### Changes

* Autocomplete only applies when pressing TAB
* Added 3 image control inversion settings, one for each slider
* Inverted default image zoom in/out to match the slider

## Build 4: Autocomplete

### Additions

* NikZapp is now a contributor!
* Added autocomplete! Hell yeah
  * Please let us know about bugs!
* Added icon
* Settings tab now has an option to change websocket and/or attempt manual reconnect
* Added theme color setting
* Active users tab can now set nicknames
* Added a boot splash
* Added sounds for: opening, closing, sending, compilation failure, showing/hiding channel, unseen message is received, saving/cancelling dictionary changes
* Added a setting for sound volume

### Changes

* Pressing enter (but not shift+enter) will now count as pressing save in the dictionary edit popup
* Changing dictionary entries no longer resets the search
* Potentially improved signal name editing
* @ and $ are now blacklisted from signal names. This matches the game itself, so it shouldn't affect many people. I have plans for these symbols.
  * To be clear: signals with these characters in their names still work. New signals or name-changing no longer allows these characters.
  * Signals with these in the name may stop being supported in the future.
* Active users tab is more vertical
* If no dictionary or an empty dictionary is loaded, the "open/load dictionary" button will throw a rave
* Images can now be dragged to control the pitch/yaw sliders indirectly. Hovering over one and scrolling zooms.

### Fixes

* Fixed the root cause of janky multiline in the chat entry. This means automatic word wrapping is back!
* Fixed maybe-long-standing bug where sending a pipe (|) without a valid number following it causes a crash
* Can no longer type non-numbers into the number search or blacklisted characters into the name search
* Pressing the dictionary source button correctly reloads the dictionary again

## Build 3: Channels

### Additions

* Channels have been implemented primarily by [@nikzapp](https://github.com/A5TR0spud/dscr_asterclient/commits?author=NikZapp) on Discord. Hell yeah
* As a reminder:
  * Sending "|-65535 (key) (message)" will hide the message from normal chat
  * Sending "|-65534 (key)" will display messages otherwise hidden via the above method, for that specific key
  * Sending "|-65533 (key)" will stop displaying messages from that key
  * |-65536 is a special key that will show all available channels when enabled via |-65534
* Note: if a channel is selected, "|-65535 (key)" will automatically be prepended, unless the sent message starts with |-65535
* Added computer message for failure to name something identically to an existing signal

### Changes

* Identicons no longer render via shader
* Pressing enter on the signal name search/create bar now acts as though the button has been pressed

## Build 2: Visual Information

### Additions

* Images now render. Hell yeah.
  * Colors courtesy of [@elnico56 on Discord and dixonary on Github](https://github.com/dixonary/mfds-server/blob/0d359cef41a64cfe2bddbacb12898f066fa099b8/public/mfds.js#L1009-L1034)
  * Added a setting for whether new images should be visible by default

### Fixes

* Disabled context menu in dictionary editor popup
* Deleting a signal now properly saves
* Fixed the |-25 button not going away when shooed (changing max length setting)

## Build 1: Some QoL

### Additions

* Dictionary now has a button to edit default formatting
* Added a save/load for preferred callsign. It gets set when manually changing callsign and gets queried every load
* Added a save/load system to be used for settings
  * Added a setting for formatting. It defaults to on.
  * Transmissions with more than 63 signals now get truncated with |-25 and an option to expand it. Setting ranges from 31 to 511.
  * Added font size setting
* Clicking the transmission number now has an option to copy raw signals. This is a temporary location while I think of a more visible place to put it that doesn't mess with formatting
* Now displays system messages for:
  * Connecting, disconnecting, reconnecting
  * Trying to send a transmission too large
  * Failure to parse a word, with the word(s) that failed

### Changes

* Parsing no longer allows indefinitely long signal names. They are capped to 20 characters, like the editor. This shouldn't affect very many people and makes parsing a LOT faster on long transmissions.
* Timestamps are now hidden unless hovering over the message (except for system messages, which always display them)
* Quartered the tolerance of auto-scroll (reduced range from 100px to 25px)
* Disabled context menus of various text boxes due to its ability to insert formatting characters
* Consecutive messages by the same user no longer have a separating dashed line
* Now handles proper closure, so phantom callsigns should be less common (still happens if connection is lost and then the client is closed before reconnecting)
* Disabled word wrapping on transmission input, as it was hijacking the cursor (manual new lines still seem buggy(?), but less so)

### Fixed Bugs

* Clicking on a message while the dictionary editor popup is open no longer eats the input and will properly close the editor


## Build 0: "Minimum Viable Product"

An alternative interface for [DSCR](https://dscr.dixonary.co.uk/)

### Supported DSCR Features

* Send and receive messages with a choosable callsign
* Send unknown signals by "pipe escaping" (|-#### -> @-####_UNDEF)
* Colored callsigns and identicons
* Display of online user count
* A link to DSVE

### Unsupported DSCR Features

Currently. I plan to implement many/all of these.
* Image rendering
* Long transmission truncation
* Saving callsigns so you don't have to re-pick it every time it opens
* Error messages for failures to parse, connect, etc
* Encryption/channels (-65533, -65534, -65535, -65536)
* Copying raw signals (|-####) from any transmission
* Audio, themes, toggles

### DSCR Differences

* If there is no dictionary found upon opening, it will create an empty dictionary and open its file location. You have 60 seconds to replace it for it to automatically refresh. If time runs out, you can manually reload the dictionary from file by clicking the -40 button near the top right. This will open the file location again, just in case. The dictionary must be named "DICTIONARY-1.save", it will not recognize the file otherwise.
* Editing dictionary formatting (except defaults), notes, and names
* Searching the dictionary by number and/or name
* Creating and deleting dictionary entries
* Display of currently online users' callsigns
* Timestamps of how long ago a message was received, in alien units
* Multi-line transmission editor (hold shift and press enter for a newline; enter on its own tries to send the message)
* Dictionary-chat split can be resized

### Extra Planned Features

* Editing default formatting
* Confirmation for deleting dictionary entries
* Settings
* Macro-Dictionary

### Known Bugs

* While typing a message, sometimes the cursor/caret will arbitrarily decide to stop behaving

### Potential Bugs

* Auto-scrolling to the most recent transmission might have some jank. It seemed to work from my limited testing but ya never know
