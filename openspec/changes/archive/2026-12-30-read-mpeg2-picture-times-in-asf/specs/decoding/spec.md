## ADDED Requirements

### Requirement: Frame times of MPEG-2 video in ASF

Where the ASF count finds one increasing time per MPEG-2 picture, the decoder SHALL use
those times in order for the frames it shows. A media object without a picture SHALL take
no time, and the fragments of one object SHALL give it only one time.

#### Scenario: A complete video at 25 frames per second

- **WHEN** an ASF file holds 50 MPEG-2 pictures at 0, 40, 80 ms and so on to 1,960 ms,
  including when objects span packets or an object of zero stuffing comes first
- **THEN** the first frame lasts 40 ms, each following frame lasts 40 ms, the last ends at
  2,000 ms and no slot is empty

#### Scenario: A picture missing within the video

- **WHEN** the file holds the pictures at 0, 40, 80, 120, 160, 240, 280 and 320 ms
- **THEN** only the slot at 200 ms is empty

#### Scenario: B pictures shown before a reference picture

- **WHEN** nine MPEG-2 pictures with B pictures have increasing object times from 0 to
  320 ms in steps of 40 ms
- **THEN** the frames in display order start at 0, 40, 80, 120, 160, 200, 240, 280 and 320 ms
