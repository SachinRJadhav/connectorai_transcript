class SimpleSummarizer

  def self.call(text)
    return "No content provided." if text.blank?

    sentences = text.split(/\.|\?|!/)
    summary = if sentences.size > 2
                sentences.first(2).join(". ") + "."
              else
                sentences.join(". ") + "."
              end

    "Summary: #{summary.strip}"
  end

  def initialize(text, max_sentences: 3)
    @text = text.to_s
    @max_sentences = max_sentences
  end

  def summarize
    return '' if @text.blank?
    sentences = @text.split(/(?<=[.?!])\s+/)
    return @text if sentences.size <= @max_sentences
    freqs = word_freq(@text)
    ranked = sentences.sort_by { |s| -score(s, freqs) }
    ranked.first(@max_sentences).join(' ')
  end

  private

  def word_freq(text)
    freq = Hash.new(0)
    text.scan(/\w+/).each { |w| freq[w.downcase] += 1 }
    freq
  end

  def score(sentence, freqs)
    sentence.scan(/\w+/).sum { |w| freqs[w.downcase] || 0 }
  end
end
