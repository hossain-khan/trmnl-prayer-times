# frozen_string_literal: true

require 'json'

# This plugin's tests, run with `./bin/trmnlp test` (add `--report report` for a page of every screen it drew).
# Docs: https://github.com/usetrmnl/trmnlp/blob/main/docs/testing.md
RSpec.describe 'Islamic Prayer Times' do
  let(:sample_data) do
    JSON.parse(File.read(File.expand_path('../assets/sample-response/toronto.json', __dir__)))
  end

  let(:polling_url) do
    'https://api.aladhan.com/v1/timingsByAddress/now?address=Toronto&method=3'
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

    it 'formats times in 12-hour format when time_format is 12h' do
      screen = trmnl.render(
        view: 'full',
        mocks:,
        custom_fields: custom_fields.merge('time_format' => '12h')
      )
      expect(screen).to have_text('11:10 AM')
      expect(screen).to have_text('5:28 PM')
      expect(screen).to have_no_overflow
      expect(screen).to have_no_problems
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
                screen = trmnl.render(
                  view:,
                  device:,
                  orientation:,
                  now: '2025-01-01T18:00:00Z',
                  mocks: scenario_mocks,
                  custom_fields: custom_fields.merge(scenario[:fields])
                )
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
