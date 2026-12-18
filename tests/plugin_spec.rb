# frozen_string_literal: true

require 'json'

# This plugin's tests, run with `./bin/trmnlp test` (add `--report report` for a page of every screen it drew).
# Docs: https://github.com/usetrmnl/trmnlp/blob/main/docs/testing.md
RSpec.describe 'Islamic Prayer Times' do
  let(:sample_data) do
    JSON.parse(File.read(File.expand_path('../assets/sample-response/toronto.json', __dir__)))
  end

  let(:polling_url) do
    'https://api.aladhan.com/v1/timingsByAddress/now?address=Toronto&method=3&school=0&adjustment=0'
  end

  let(:mocks) do
    {
      polling_url => {
        json: sample_data
      },
      '*' => {
        json: sample_data
      }
    }
  end

  let(:custom_fields) do
    {
      'address' => 'Toronto',
      'method' => '3',
      'school' => '0',
      'hijri_adjustment' => '0',
      'time_format' => '24h',
      'show_hijri_date' => 'true',
      'custom_title' => 'Prayer Times',
      'highlight_prayer_mode' => 'current'
    }
  end

  it_behaves_like 'a publishable recipe'

  context 'with sample data' do
    %w[full half_horizontal half_vertical quadrant].each do |view|
      it "renders the #{view} view without overflow or problems" do
        screen = trmnl.render(view:, mocks:, custom_fields:)
        expect(screen).to have_text('Fajr')
        expect(screen).to have_text('11:10')
        expect(screen).to have_no_overflow
        expect(screen).to have_no_problems
      end
    end

    it 'renders cleanly at large text scale without overflow' do
      screen = trmnl.render(view: 'full', text_scale: 'large', mocks:, custom_fields:)
      expect(screen).to have_text('Fajr')
      expect(screen).to have_no_overflow
      expect(screen).to have_no_problems
    end

    %w[full half_horizontal half_vertical quadrant].each do |view|
      it "formats times in 12-hour format on #{view} when time_format is 12h" do
        screen = trmnl.render(
          view:,
          mocks:,
          custom_fields: custom_fields.merge('time_format' => '12h')
        )
        expect(screen).to have_text('11:10 AM')
        expect(screen).to have_text('5:28 PM')
        expect(screen).to have_no_cut_text
        expect(screen).to have_no_overflow
        expect(screen).to have_no_problems
      end
    end

    it 'hides Hijri date when show_hijri_date is false' do
      screen = trmnl.render(
        view: 'full',
        mocks:,
        custom_fields: custom_fields.merge('show_hijri_date' => 'false')
      )
      expect(screen).to have_text('January')
      expect(screen).not_to have_text('Rajab')
      expect(screen).to have_no_overflow
    end

    it 'does not duplicate the location in full view when Hijri date is hidden' do
      screen = trmnl.render(
        view: 'full',
        mocks:,
        custom_fields: custom_fields.merge('show_hijri_date' => 'false')
      )
      expect(screen).to have_css('.title_bar .instance', text: 'Toronto')
      expect(screen.text.scan('Toronto').size).to eq(1)
      expect(screen).to have_no_overflow
    end

    it 'does not leak stale location metadata in the unconfigured empty state' do
      empty_payload = { 'code' => 200, 'status' => 'OK', 'data' => nil }
      empty_mocks = { polling_url => { json: empty_payload }, '*' => { json: empty_payload } }
      %w[full half_horizontal half_vertical quadrant].each do |view|
        screen = trmnl.render(view:, mocks: empty_mocks, custom_fields:)
        expect(screen).to have_text('Location')
        expect(screen).not_to have_css('.title_bar .instance')
        expect(screen).not_to have_text('Toronto')
        expect(screen).to have_no_overflow
        expect(screen).to have_no_problems
      end
    end

    context 'across highlight_prayer_mode variations on OG and TRMNL X' do
      %w[current next off].each do |mode|
        %w[og_png v2].each do |device|
          %w[full half_horizontal half_vertical quadrant].each do |view|
            it "renders highlight_prayer_mode=#{mode} on #{device} (#{view})" do
              screen = trmnl.render(
                view:,
                device:,
                now: '2025-01-01T18:00:00Z',
                mocks:,
                custom_fields: custom_fields.merge('highlight_prayer_mode' => mode)
              )
              expect(screen).to have_text('Dhuhr')
              expect(screen).to have_no_cut_text
              expect(screen).to have_no_overflow
              expect(screen).to have_no_problems
            end
          end
        end
      end
    end

    context 'active prayer window logic (Sahih Muslim 612)' do
      let(:window_payload) do
        cloned = JSON.parse(JSON.generate(sample_data))
        cloned['data']['timings'] = {
          'Fajr' => '05:30',
          'Sunrise' => '07:00',
          'Dhuhr' => '12:30',
          'Asr' => '15:30',
          'Sunset' => '17:45',
          'Maghrib' => '17:45',
          'Isha' => '19:15',
          'Midnight' => '23:37'
        }
        cloned
      end

      let(:window_mocks) { { '*' => { json: window_payload } } }

      {
        '2025-01-01T06:00:00-05:00' => 'Fajr',
        '2025-01-01T09:00:00-05:00' => nil,
        '2025-01-01T13:00:00-05:00' => 'Dhuhr',
        '2025-01-01T16:00:00-05:00' => 'Asr',
        '2025-01-01T18:00:00-05:00' => 'Maghrib',
        '2025-01-01T21:00:00-05:00' => 'Isha',
        '2025-01-01T23:45:00-05:00' => nil,
        '2025-01-01T02:00:00-05:00' => nil
      }.each do |timestamp, expected_active|
        it "highlights #{expected_active || 'nothing'} at #{timestamp} without layout issues" do
          screen = trmnl.render(
            view: 'full',
            now: timestamp,
            mocks: window_mocks,
            custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
          )
          if expected_active
            expect(screen).to have_css('.bg--black', text: expected_active)
          else
            expect(screen).not_to have_css('.bg--black')
          end
          expect(screen).to have_no_cut_text
          expect(screen).to have_no_overflow
          expect(screen).to have_no_problems
        end
      end

      %w[full half_horizontal half_vertical quadrant].each do |view|
        it "renders Isha and post-Midnight gap cleanly across #{view}" do
          isha_screen = trmnl.render(
            view:,
            now: '2025-01-01T21:00:00-05:00',
            mocks: window_mocks,
            custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
          )
          expect(isha_screen).to have_css('.bg--black', text: 'Isha')
          expect(isha_screen).to have_no_cut_text
          expect(isha_screen).to have_no_overflow
          expect(isha_screen).to have_no_problems

          gap_screen = trmnl.render(
            view:,
            now: '2025-01-01T23:45:00-05:00',
            mocks: window_mocks,
            custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
          )
          expect(gap_screen).not_to have_css('.bg--black')
          expect(gap_screen).to have_no_cut_text
          expect(gap_screen).to have_no_overflow
          expect(gap_screen).to have_no_problems
        end
      end

      it 'handles Islamic Midnight wrapping past 00:00 for Isha' do
        wrap_payload = JSON.parse(JSON.generate(window_payload))
        wrap_payload['data']['timings'].merge!('Fajr' => '04:30', 'Isha' => '21:30', 'Midnight' => '00:30')
        wrap_mocks = { '*' => { json: wrap_payload } }

        after_midnight_isha = trmnl.render(
          view: 'full',
          now: '2025-01-01T00:15:00-05:00',
          mocks: wrap_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(after_midnight_isha).to have_css('.bg--black', text: 'Isha')

        past_islamic_midnight = trmnl.render(
          view: 'full',
          now: '2025-01-01T00:35:00-05:00',
          mocks: wrap_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(past_islamic_midnight).not_to have_css('.bg--black')
      end

      {
        '2025-01-01T02:00:00-05:00' => 'Fajr',
        '2025-01-01T09:00:00-05:00' => 'Dhuhr',
        '2025-01-01T13:00:00-05:00' => 'Asr',
        '2025-01-01T16:00:00-05:00' => 'Maghrib',
        '2025-01-01T18:00:00-05:00' => 'Isha',
        '2025-01-01T21:00:00-05:00' => 'Fajr'
      }.each do |timestamp, expected_next|
        it "highlights next prayer #{expected_next} with NEXT PRAYER badge at #{timestamp} when mode is next" do
          screen = trmnl.render(
            view: 'full',
            now: timestamp,
            mocks: window_mocks,
            custom_fields: custom_fields.merge('highlight_prayer_mode' => 'next')
          )
          expect(screen).to have_css('.bg--black', text: expected_next)
          expect(screen).to have_css('.label--inverted', text: 'NEXT PRAYER')
          expect(screen).not_to have_css('.label--inverted', text: /NOW:/)
          expect(screen).to have_no_cut_text
          expect(screen).to have_no_overflow
          expect(screen).to have_no_problems
        end
      end

      %w[full half_horizontal half_vertical quadrant].each do |view|
        it "highlights upcoming prayer and shows NEXT PRAYER badge on #{view} when mode is next" do
          screen = trmnl.render(
            view:,
            now: '2025-01-01T13:00:00-05:00',
            mocks: window_mocks,
            custom_fields: custom_fields.merge('highlight_prayer_mode' => 'next')
          )
          expect(screen).to have_css('.bg--black', text: 'Asr')
          expect(screen).to have_css('.label--inverted', text: 'NEXT PRAYER')
          expect(screen).not_to have_css('.label--inverted', text: /NOW:/)
          expect(screen).to have_no_cut_text
          expect(screen).to have_no_overflow
          expect(screen).to have_no_problems
        end
      end

      it 'disables prayer row highlighting when mode is off' do
        screen = trmnl.render(
          view: 'full',
          now: '2025-01-01T13:00:00-05:00',
          mocks: window_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'off')
        )
        expect(screen).not_to have_css('.bg--black')
        expect(screen).to have_css('.label--inverted', text: 'NEXT PRAYER')
        expect(screen).to have_no_overflow
        expect(screen).to have_no_problems
      end

      it "switches Dhuhr to Jumu'ah on Fridays across hero, badge, and timetable" do
        friday_payload = JSON.parse(JSON.generate(window_payload))
        friday_payload['data']['date']['gregorian']['weekday']['en'] = 'Friday'
        friday_mocks = { '*' => { json: friday_payload } }

        before_jumuah = trmnl.render(
          view: 'full',
          now: '2025-01-03T09:00:00-05:00',
          mocks: friday_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'next')
        )
        expect(before_jumuah).to have_css('.bg--black', text: "Jumu'ah")
        expect(before_jumuah).to have_css('.label--inverted', text: 'NEXT PRAYER')
        expect(before_jumuah).not_to have_text('Dhuhr')

        during_jumuah = trmnl.render(
          view: 'full',
          now: '2025-01-03T13:00:00-05:00',
          mocks: friday_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(during_jumuah).to have_css('.bg--black', text: "Jumu'ah")
        expect(during_jumuah).to have_css('.label--inverted', text: "NOW: JUMU'AH")
        expect(during_jumuah).to have_no_cut_text
        expect(during_jumuah).to have_no_overflow
      end

      it 'renders accurate next-prayer countdown and window progress across windows' do
        morning = trmnl.render(
          view: 'full',
          now: '2025-01-01T06:00:00-05:00',
          mocks: window_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(morning).to have_text('in ~6h 30m')
        expect(morning).to have_text('7% elapsed')

        pre_dhuhr = trmnl.render(
          view: 'full',
          now: '2025-01-01T12:00:00-05:00',
          mocks: window_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(pre_dhuhr).to have_text('in ~30m')
        expect(pre_dhuhr).to have_text('92% elapsed')

        night = trmnl.render(
          view: 'full',
          now: '2025-01-01T21:00:00-05:00',
          mocks: window_mocks,
          custom_fields: custom_fields.merge('highlight_prayer_mode' => 'current')
        )
        expect(night).to have_text('in ~8h 30m')
        expect(night).to have_text('17% elapsed')
      end

      it 'falls back cleanly for empty custom_title and disabled Hijri date' do
        screen = trmnl.render(
          view: 'half_horizontal',
          now: '2025-01-01T13:00:00-05:00',
          mocks: window_mocks,
          custom_fields: custom_fields.merge('custom_title' => '', 'show_hijri_date' => 'false')
        )
        expect(screen).to have_css('.title_bar .title', text: 'Prayer Times')
        expect(screen).to have_css('.title_bar .instance', text: 'Toronto')
        expect(screen).to have_no_overflow
        expect(screen).to have_no_problems
      end
    end
  end

  # Stress-test realistic data edge cases across devices, orientations, and all 4 views.
  # Output is parsed by `scripts/generate-layout-tests-md.js` to build `tests/LAYOUT_TESTS.md`.
  context 'data variation scenarios' do
    scenarios = [
      {
        id: 'empty',
        label: 'Empty / unconfigured state',
        payload: { 'code' => 200, 'status' => 'OK', 'data' => nil },
        fields: {},
        expected_text: 'Location'
      },
      {
        id: 'minimal',
        label: 'Minimal 24h without Hijri',
        payload: nil,
        fields: { 'time_format' => '24h', 'show_hijri_date' => 'false', 'highlight_prayer_mode' => 'off' },
        expected_text: '11:10'
      },
      {
        id: 'long_text',
        label: 'Long Hijri month, custom title, and 12h format',
        payload_overrides: {
          'hijri_month' => 'Jumada al-Akhirah',
          'gregorian_month' => 'September',
          'weekday' => 'Wednesday'
        },
        fields: { 'time_format' => '12h', 'show_hijri_date' => 'true', 'custom_title' => 'Toronto Islamic Prayer Times' },
        expected_text: '11:10 AM'
      },
      {
        id: 'dense',
        label: 'Active prayer highlight with Hijri & 12h',
        payload: nil,
        fields: { 'time_format' => '12h', 'show_hijri_date' => 'true', 'highlight_prayer_mode' => 'current' },
        expected_text: '5:28 PM'
      },
      {
        id: 'toggled',
        label: 'Next prayer mode with empty custom title',
        payload: nil,
        fields: { 'time_format' => '24h', 'show_hijri_date' => 'false', 'custom_title' => '', 'highlight_prayer_mode' => 'next' },
        expected_text: '23:38'
      },
      {
        id: 'after_midnight',
        label: 'Post-Midnight gap (no prayer highlighted)',
        payload: nil,
        now: '2025-01-01T11:00:00Z',
        fields: { 'time_format' => '12h', 'show_hijri_date' => 'true', 'highlight_prayer_mode' => 'current' },
        expected_text: '11:10 AM'
      },
      {
        id: 'dark_mode',
        label: 'Dark mode (inverted palette)',
        payload: nil,
        fields: {},
        dark_mode: true,
        expected_text: '11:10'
      }
    ]

    targets = %w[og_png og_bwry v2]

    scenarios.each do |scenario|
      context "[#{scenario[:id]}] #{scenario[:label]}" do
        targets.each do |device|
          %w[landscape portrait].each do |orientation|
            %w[full half_horizontal half_vertical quadrant].each do |view|
              it "renders on #{device} (#{orientation}, #{view})" do
                payload = if scenario[:payload]
                            scenario[:payload]
                          elsif scenario[:payload_overrides]
                            cloned = JSON.parse(JSON.generate(sample_data))
                            cloned['data']['date']['hijri']['month']['en'] = scenario[:payload_overrides]['hijri_month']
                            cloned['data']['date']['gregorian']['month']['en'] = scenario[:payload_overrides]['gregorian_month']
                            cloned['data']['date']['gregorian']['weekday']['en'] = scenario[:payload_overrides]['weekday']
                            cloned
                          else
                            sample_data
                          end

                scenario_mocks = {
                  polling_url => { json: payload }
                }
                render_opts = {
                  view:,
                  device:,
                  orientation:,
                  now: scenario[:now] || '2025-01-01T18:00:00Z',
                  mocks: scenario_mocks,
                  custom_fields: custom_fields.merge(scenario[:fields])
                }
                render_opts[:dark_mode] = true if scenario[:dark_mode]
                screen = trmnl.render(**render_opts)
                expect(screen.text.gsub(/\s+/, ' ')).to include(scenario[:expected_text])
                expect(screen).to have_no_cut_text
                expect(screen).to have_no_overflow
                expect(screen).to have_no_problems
              end
            end
          end
        end
      end
    end
  end
end
