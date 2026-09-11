# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SeoMetaTagsHelper, type: :helper do
  before do
    allow(helper).to receive(:controller_path).and_return('user/finance/dashboards')
    allow(helper).to receive(:controller_name).and_return('dashboards')
  end

  describe '#seo_brand_name' do
    it 'returns FinTrack 360 for finance module controllers' do
      expect(helper.seo_brand_name).to eq('FinTrack 360')
    end

    it 'returns Rocket Station for non-finance controllers' do
      allow(helper).to receive(:controller_path).and_return('user/profiles')
      allow(helper).to receive(:controller_name).and_return('profiles')

      expect(helper.seo_brand_name).to eq('Rocket Station')
    end
  end

  describe '#seo_full_brand_title' do
    it 'returns FinTrack 360 | Wealth Management for finance module' do
      expect(helper.seo_full_brand_title).to eq('FinTrack 360 | Wealth Management')
    end

    it 'returns Rocket Station for non-finance module' do
      allow(helper).to receive(:controller_path).and_return('user/profiles')
      allow(helper).to receive(:controller_name).and_return('profiles')

      expect(helper.seo_full_brand_title).to eq('Rocket Station')
    end
  end

  describe '#seo_page_title' do
    it 'maps finance dashboards to Dashboard Overview' do
      expect(helper.seo_page_title).to eq('Dashboard Overview')
    end

    it 'maps finance records to Transactions Ledger' do
      allow(helper).to receive(:controller_name).and_return('records')
      expect(helper.seo_page_title).to eq('Transactions Ledger')
    end

    it 'maps finance accounts to Accounts & Wallets' do
      allow(helper).to receive(:controller_name).and_return('accounts')
      expect(helper.seo_page_title).to eq('Accounts & Wallets')
    end

    it 'maps finance plannings to Budget Planning & Envelopes' do
      allow(helper).to receive(:controller_name).and_return('plannings')
      expect(helper.seo_page_title).to eq('Budget Planning & Envelopes')
    end

    it 'prioritizes content_for(:page) if set' do
      helper.content_for(:page, 'Custom Monthly Summary')
      expect(helper.seo_page_title).to eq('Custom Monthly Summary')
    end
  end

  describe '#seo_meta_tag_title' do
    it 'formats default finance title as Page | Brand' do
      expect(helper.seo_meta_tag_title).to eq('Dashboard Overview | FinTrack 360')
    end

    it 'includes content_for(:title) when provided' do
      helper.content_for(:title, 'March 2026')
      expect(helper.seo_meta_tag_title).to eq('March 2026 | Dashboard Overview | FinTrack 360')
    end

    it 'does not contain legacy placeholder DR. KO' do
      expect(helper.seo_meta_tag_title).not_to include('DR. KO')
    end
  end

  describe '#seo_card_meta_tag_title' do
    it 'formats card title with full brand and tagline' do
      expect(helper.seo_card_meta_tag_title).to eq('Dashboard Overview | FinTrack 360 | Wealth Management')
    end

    it 'does not contain legacy placeholder KO SKIN SPECIALIST' do
      expect(helper.seo_card_meta_tag_title).not_to include('KO SKIN SPECIALIST')
    end
  end

  describe '#seo_meta_tag_description' do
    it 'returns curated description for dashboards' do
      expect(helper.seo_meta_tag_description).to include('wealth management analytics on FinTrack 360')
    end

    it 'returns curated description for records' do
      allow(helper).to receive(:controller_name).and_return('records')
      expect(helper.seo_meta_tag_description).to include('financial transaction ledger on FinTrack 360')
    end

    it 'returns content_for(:description) override when present' do
      helper.content_for(:description, 'Custom overview description for testing.')
      expect(helper.seo_meta_tag_description).to eq('Custom overview description for testing.')
    end
  end

  describe '#seo_meta_tag_category' do
    it 'returns finance keywords for finance module' do
      expect(helper.seo_meta_tag_category).to include('FinTrack 360')
      expect(helper.seo_meta_tag_category).to include('wealth management')
    end

    it 'returns content_for(:category) override when present' do
      helper.content_for(:category, 'custom, finance, tags')
      expect(helper.seo_meta_tag_category).to eq('custom, finance, tags')
    end

    it 'does not contain DR. KO' do
      expect(helper.seo_meta_tag_category).not_to include('DR. KO')
    end
  end

  describe '#build_meta_tags and OpenGraph / Twitter tags' do
    let(:meta_tags) { helper.build_meta_tags }

    it 'constructs proper og:site_name' do
      expect(meta_tags[:og][:site_name]).to eq('FinTrack 360')
    end

    it 'sets og:type to website' do
      expect(meta_tags[:og][:type]).to eq('website')
    end

    it 'sets twitter card to summary' do
      expect(meta_tags[:twitter][:card]).to eq('summary')
    end

    it 'does not leak DR. KO anywhere in the meta tags hash' do
      serialized = meta_tags.to_s
      expect(serialized).not_to include('DR. KO')
      expect(serialized).not_to include('KO SKIN SPECIALIST')
    end
  end
end
