## MODIFIED Requirements

### Requirement: The window of a rule set

A rule set's entry SHALL give its main window in frame pixels, or none for the whole frame.
It SHALL list extra windows of a stated screen in `other_windows`, which is empty where there are none.
Each window SHALL give its 10 degree field's area in whole pixels as `field_pixels`. The
area limit SHALL express the rule's share of that field as a share of the window's pixels.
HTML SHALL give each window's size and the pixel count of its field.

#### Scenario: WCAG under the default viewing condition

- **WHEN** a 1920 by 1080 video is analysed under WCAG 2.3.1 without a stated screen or a size
  shown at
- **THEN** the entry gives a window of 341 by 256 pixels that holds a field of 87,296 pixels
- **AND** the HTML report says "Window of the area limit: 341 x 256 pixels of the frame, holding
  a 10 degree field of 87,296 pixels that the limit is a share of."

#### Scenario: A window larger than its field

- **WHEN** a 64 by 36 video flashes in every pixel under WCAG 2.3.1 without a stated screen or a
  size shown at, so that the field is 11.37 by 8.53 pixels, 96.996 in all
- **THEN** the entry gives a window of 12 by 9 pixels that holds a field of 96 pixels
- **AND** the failure's area is 100% of the window's 108 pixels against a limit of 24 of them,
  and the summary reads "100% of a 12×9 px window (max 22.222222%)"

#### Scenario: A rule set on the whole frame

- **WHEN** a report holds an ITU-R BT.1702-3 entry
- **THEN** the entry gives no window

#### Scenario: WCAG on a stated screen

- **WHEN** a 1920 by 1080 video is analysed under WCAG 2.3.1 for a screen of 509 by 286 mm seen
  from 711 mm
- **THEN** the entry gives a window of 469 by 352 pixels with `field_pixels` of 164,660
- **AND** `other_windows` holds a window of 369 by 470 pixels with `field_pixels` of 173,343
- **AND** the HTML report joins both windows with " and " and says a frame fails when it fails in
  any of them

#### Scenario: Three or more windows

- **WHEN** a rule set reports three or more windows of the area limit
- **THEN** the HTML report puts "; and " before the last window and "; " between all the others,
  because each window's description contains a comma
- **AND** it says a frame fails when it fails in any of them
