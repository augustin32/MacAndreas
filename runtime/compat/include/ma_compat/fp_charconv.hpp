// Sequoia (macOS 15) compatibility: libc++ marks floating-point std::from_chars as
// introduced in macOS 26.0. This header-only replacement parses with strtod_l in the
// C locale and keeps std::from_chars' contract (no leading whitespace or '+', result
// reports the end pointer and errc).
#pragma once

#include <cerrno>
#include <charconv>
#include <cmath>
#include <cstdlib>
#include <string>
#include <system_error>
#include <type_traits>
#include <xlocale.h>

namespace ma::compat {

template <typename T>
    requires std::is_floating_point_v<T>
inline std::from_chars_result from_chars_fp(const char* first, const char* last, T& value) {
    if (first == last || *first == ' ' || *first == '\t' || *first == '\n' || *first == '\r' ||
        *first == '\f' || *first == '\v' || *first == '+') {
        return {first, std::errc::invalid_argument};
    }
    static locale_t c_locale = newlocale(LC_ALL_MASK, "C", nullptr);
    std::string buf(first, last);
    char* end = nullptr;
    errno = 0;
    double parsed = strtod_l(buf.c_str(), &end, c_locale);
    size_t consumed = static_cast<size_t>(end - buf.c_str());
    if (consumed == 0) {
        return {first, std::errc::invalid_argument};
    }
    const char* ptr = first + consumed;
    if (errno == ERANGE || (std::is_same_v<T, float> && std::isfinite(parsed) &&
                            std::fabs(parsed) > 3.4028234663852886e38)) {
        return {ptr, std::errc::result_out_of_range};
    }
    value = static_cast<T>(parsed);
    return {ptr, std::errc{}};
}

}  // namespace ma::compat
