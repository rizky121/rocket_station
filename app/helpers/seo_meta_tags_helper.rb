# frozen_string_literal: true

module SeoMetaTagsHelper
  # Seach Engine Optimization (SEO) [Start]

  def build_card_meta_tags
    {
      title: seo_card_meta_tag_title, description: seo_meta_tag_description,
      image: main_image_meta_tags, image_src: seo_meta_tag_image,
      keywords: seo_card_meta_tag_category,
      og: og_card_meta_tags,
      twitter: twitter_card_meta_tags,
    }
  end

  def build_meta_tags
    {
      title: seo_meta_tag_title, description: seo_meta_tag_description,
      keywords: seo_meta_tag_category,
      og: og_meta_tags,
      twitter: twitter_meta_tags,
    }
  end

  def og_card_meta_tags
    {
      title: seo_card_meta_tag_title, description: seo_meta_tag_description,
      image: seo_meta_tag_image_properties,
      url: seo_meta_tag_url, site_name: seo_card_meta_tag_title,
      type: seo_card_meta_tag_title
    }
  end

  def og_meta_tags
    {
      title: seo_meta_tag_title, description: seo_meta_tag_description,
      image: seo_meta_tag_image_properties,
      url: seo_meta_tag_url, site_name: seo_meta_tag_title,
      type: seo_meta_tag_title
    }
  end

  def main_image_meta_tags
    {
      _: seo_meta_tag_image,
      width: 300,
      height: 200,
      itemprop: 'image'
    }
  end

  def twitter_card_meta_tags
    {
      title: seo_card_meta_tag_title, description: seo_meta_tag_description,
      site: seo_meta_tag_url,
      creator: '@author_handle', card: 'summary',
      image: main_image_meta_tags
    }
  end

  def twitter_meta_tags
    {
      title: seo_meta_tag_title, description: seo_meta_tag_description,
      image: seo_meta_tag_image, site: seo_meta_tag_url,
      creator: '@author_handle', card: 'summary'
    }
  end

  def seo_card_meta_tag_title
    "#{content_for(:page)} | KO SKIN SPECIALIST"
  end

  def seo_card_meta_tag_category
    return "DR. KO | #{seo_card_meta_tag_title}" unless content_for?(:category)

    content_for(:category)
  end

  def seo_meta_tag_title
    page = content_for(:page) || controller_name.titleize

    return "#{page} | DR. KO" unless content_for?(:title)

    "#{content_for(:title)} | #{page} | DR. KO"
  end

  def seo_meta_tag_description
    return unless content_for?(:description)

    content_for(:description)
  end

  def seo_meta_tag_category
    return "DR. KO | #{seo_meta_tag_title}" unless content_for?(:category)

    content_for(:category)
  end

  def seo_meta_tag_url
    return default_web_url unless content_for?(:url)

    content_for(:url)
  end

  def seo_meta_tag_image
    return unless content_for?(:image)

    image_url = URI.parse(content_for(:image))
    return sanitize_text(content_for(:image)) if image_url.host

    sanitize_text("#{default_web_url}#{content_for(:image)}")
  rescue URI::InvalidURIError
    sanitize_text("#{default_web_url}#{content_for(:image)}")
  end

  def seo_meta_tag_image_properties
    image_type = seo_meta_tag_image.to_s.split('.').last
    return {} unless image_type.present?

    {
      _: seo_meta_tag_image,
      url: seo_meta_tag_image,
      type: "image/#{image_type}",
      width: 300,
      height: 200
    }
  end

  # Seach Engine Optimization (SEO) [End]
end
