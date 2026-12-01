# Operations and commands are called with one params hash, but their
# #process / #setup_model! methods are written either with a positional
# `params` argument or with keyword arguments. Ruby 3 no longer converts a
# trailing hash into keywords, so pick the calling style from the signature.
module KeywordDispatch
  KEYWORD_TYPES = [:key, :keyreq, :keyrest].freeze

  def self.call(receiver, method_name, params)
    takes_keywords = receiver.method(method_name).parameters.any? { |type, _| KEYWORD_TYPES.include?(type) }
    if takes_keywords
      receiver.public_send(method_name, **params.to_h.symbolize_keys)
    else
      receiver.public_send(method_name, params)
    end
  end
end
