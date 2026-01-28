require 'rails_helper'

RSpec.describe Api::ReleasesController, type: :controller do
  
  describe "GET #index" do
    let!(:artist_a) { create(:artist, name: "Artist A") }
    let!(:artist_b) { create(:artist, name: "Artist B") }
    let!(:album_old) do
      create(:album, name: "Old Album", duration_in_minutes: 42, artist: artist_a)
    end
    
    let!(:album_new) do
      create(:album, name: "New Album", duration_in_minutes: 55, artist: artist_b)
    end
    
    let!(:release_1) do
      create(:release,
            name: "Release Past 1",
            released_at: 2.months.ago).tap do |release|
        album_old.update!(release: release)
        release.artists << artist_a
      end
    end
    
    let!(:release_2) do
      create(:release,
            name: "Release Past 2",
            released_at: 3.weeks.ago).tap do |release|
        album_old.update!(release: release)
        release.artists << [artist_a, artist_b]
      end
    end
    
    let!(:release_future) do
      create(:release,
            name: "Upcoming Release",
            released_at: 2.weeks.from_now).tap do |release|
        album_new.update!(release: release)
        release.artists << artist_b
      end
    end

    context "without any filter" do
      it "returns all releases ordered by released_at DESC" do
        get :index

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json["data"].size).to eq 3
        expect(json["data"].first).to include("album", "artists")
        expect(json["data"].first["name"]).to eq "Upcoming Release"
        expect(json["data"].second["name"]).to eq "Release Past 2"
        expect(json["data"].third["name"]).to eq "Release Past 1"

        expect(json["meta"]).to include(
          "page" => 1,
          "per_page" => 10,
          "total_pages" => 1,
          "total_count" => 3
        )
      end

      it "includes nested album and artists data" do
        get :index
        json = response.parsed_body

        first = json["data"].first
        expect(first["album"]["name"]).to eq "New Album"
        expect(first["album"]["duration_in_minutes"]).to eq 55

        expect(first["artists"].size).to eq 1
        expect(first["artists"].first["name"]).to eq "Artist B"
      end
    end

    context "pagination" do
      before do
        create_list(:release, 15, released_at: Time.zone.now)
      end

      it "respects per_page parameter" do
        get :index, params: { per_page: 7 }

        json = response.parsed_body
        expect(json["data"].size).to eq 7
        expect(json["meta"]).to include(
          "per_page" => 7,
          "total_count" => 18,
          "total_pages" => 3
        )
      end

      it "respects page parameter" do
        get :index, params: { page: 2, per_page: 6 }

        json = response.parsed_body
        expect(json["data"].size).to eq 6
        expect(json["meta"]).to include(
          "page" => 2,
          "per_page" => 6,
          "total_pages" => 3,
          "total_count" => 18
        )
      end

      it "defaults to page 1 and per_page 10" do
        get :index
        json = response.parsed_body
        expect(json["meta"]).to include(
          "page" => 1,
          "per_page" => 10,
          "total_pages" => 2,
          "total_count" => 18
        )
      end
    end

    context "filter=past" do
      it "returns only past releases" do
        get :index, params: { filter: "past" }

        json = response.parsed_body
        names = json["data"].map { |r| r["name"] }

        expect(names).to include("Release Past 1")
        expect(names).not_to include("Upcoming Release")
      end
    end

    context "filter=upcoming" do
      it "returns only future releases" do
        get :index, params: { filter: "upcoming" }

        json = response.parsed_body
        names = json["data"].map { |r| r["name"] }

        expect(names).to eq ["Upcoming Release"]
      end
    end

    context "invalid filter value" do
      it "ignores unknown filter and returns all releases" do
        get :index, params: { filter: "invalid" }

        json = response.parsed_body
        expect(json["data"].size).to eq 3
      end
    end

    context "edge cases" do
      context "when a release has no associated album" do
        let!(:release_without_album) do
          create(:release,
                name: "Lonely Single",
                released_at: 1.week.ago).tap do |r|
            r.artists << artist_a
          end
        end

        it "returns the release with empty album object in JSON" do
          get :index

          json = response.parsed_body
          data = json["data"]

          lonely_release = data.find { |r| r["name"] == "Lonely Single" }
          expect(lonely_release).to be_present

          expect(lonely_release["album"]).to eq({})

          expect(lonely_release["artists"].size).to eq(1)
          expect(lonely_release["artists"].first["name"]).to eq("Artist A")
        end
      end

      context "when a release has no associated artists" do
        let!(:album_without_artists) do
          create(:album,
                name: "Instrumental Album",
                duration_in_minutes: 38)
        end

        let!(:release_without_artists) do
          create(:release,
                name: "Silent Release",
                released_at: 3.days.ago).tap do |r|
            album_without_artists.update!(release: r)
          end
        end

        it "returns the release with empty artists array in JSON" do
          get :index

          json = response.parsed_body
          data = json["data"]

          silent_release = data.find { |r| r["name"] == "Silent Release" }
          expect(silent_release).to be_present

          expect(silent_release["artists"]).to eq([])
          expect(silent_release["album"]["name"]).to eq("Instrumental Album")
          expect(silent_release["album"]["duration_in_minutes"]).to eq(38)
        end
      end
    end
  end
end